#!/usr/bin/env python3
# spec-claims.py — deterministic claim extraction for the spec-matrix skill.
#
# Purpose:   Turn a normative spec into stable, numbered claims so a compliance
#            matrix can join on ids instead of on remembered prose.
# Usage:     python3 scripts/spec-claims.py profile [root]
#            python3 scripts/spec-claims.py extract [root]
#            python3 scripts/spec-claims.py shard [root] [--count N]
#            python3 scripts/spec-claims.py merge [root]
#            python3 scripts/spec-claims.py stats [root]
# Deps:      Python 3.9+. stdlib only.
# CWD:       any. the root defaults to the current directory.
# Writes:    <root>/.spec-matrix/{profile.json,claims.jsonl,shards/input-<k>.jsonl,matrix.md}
#            merge reads shards/verdict-<k>.jsonl and writes matrix.md.
#            the shard and merge steps are deterministic. agents fill verdicts,
#            never ids and never the merge.
# Exit:      0 ok, 1 usage or no spec found, 2 unreadable input.
#
# The script never edits the spec and never edits code. It only reads.

from __future__ import annotations

import json
import os
import re
import sys
from pathlib import Path

OUT_DIR = ".spec-matrix"
SPEC_NAMES = ("SPEC.md", "spec.md", "SPECIFICATION.md")
SKIP_DIRS = {".git", ".terraform", "node_modules", "vendor", "__pycache__", ".venv"}

FENCE = re.compile(r"^```")
HEADING = re.compile(r"^(#+)\s+(.*)$")
TABLE_ROW = re.compile(r"^\s*\|.*\|\s*$")
LIST_ITEM = re.compile(r"^\s*(?:[-*+]|\d+[.)])\s+(.*)$")
NORMATIVE = re.compile(
    r"\b(must|shall|always|never|only|cannot|at most|at least|may not|is required|"
    r"are required|required|forbids?|rejects?|refuses?)\b",
    re.IGNORECASE,
)
OPERATOR = re.compile(r"[<>≤≥]=?|\b\d+\s*(?:s|m|h|d|KiB|MiB|GiB|KB|MB|GB)\b")
DECISION_ID = re.compile(r"\bD\d{1,3}[a-z]?\b")
SECTION_NUMBER = re.compile(r"^(\d+(?:\.\d+)*)[.)]?\s+")


def skip_dir(name: str) -> bool:
    return name in SKIP_DIRS or name.startswith(".")


def walk(root: Path):
    for current, dirs, files in os.walk(root):
        dirs[:] = [name for name in dirs if not skip_dir(name)]
        for name in files:
            yield Path(current) / name


def candidates(root: Path) -> list[Path]:
    found: list[Path] = []
    for path in walk(root):
        if path.suffix.lower() == ".md" and "spec" in path.name.lower():
            found.append(path)
    if not found:
        for path in walk(root):
            if path.suffix.lower() == ".md":
                found.append(path)
    return sorted(found)


def score_spec(path: Path) -> int:
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return 0
    return len(NORMATIVE.findall(text)) + len(DECISION_ID.findall(text))


def profile(root: Path) -> dict:
    names = candidates(root)
    ranked = sorted(names, key=lambda path: (path.name not in SPEC_NAMES, -score_spec(path)))
    best = [ranked[0]] if ranked else []
    second = [path for path in ranked[1:] if score_spec(path) >= 10][:3]
    code = sorted(
        {
            path.parts[len(root.parts)]
            for path in walk(root)
            if path.suffix == ".py" and len(path.parts) > len(root.parts)
        }
    )
    tests = sorted(
        {
            path.parts[len(root.parts)]
            for path in walk(root)
            if path.name.startswith("test_") and path.suffix == ".py"
        }
    )
    return {
        "spec": [str(path.relative_to(root)) for path in best + second],
        "code": code,
        "tests": tests,
        "exclude": [".git", ".terraform", "node_modules", "vendor"],
        "glossary": {},
    }


def claims_for(path: Path, root: Path) -> list[dict]:
    data = profile_data(root)
    spec_list = set(data.get("spec") or [])
    relative = str(path.relative_to(root))
    if spec_list and relative not in spec_list:
        return []
    lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
    section = "0"
    ordinal = 0
    in_fence = False
    out: list[dict] = []
    for number, raw in enumerate(lines, 1):
        if FENCE.match(raw):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        heading = HEADING.match(raw)
        if heading:
            title = heading.group(2).strip()
            numbered = SECTION_NUMBER.match(title)
            section = numbered.group(1) if numbered else re.sub(r"\W+", "-", title).strip("-")[:24]
            ordinal = 0
            continue
        text = raw.strip()
        if not text or text.startswith("|---") or set(text) <= set("|:- ".replace(" ", "")):
            continue
        item = LIST_ITEM.match(raw)
        body = (item.group(1).strip() if item else text)
        is_table = TABLE_ROW.match(raw) is not None
        is_normative = NORMATIVE.search(body) is not None
        is_operator = OPERATOR.search(body) is not None
        is_decision = DECISION_ID.search(body) is not None
        if not (is_table or is_normative or (is_operator and item) or is_decision):
            continue
        ordinal += 1
        out.append(
            {
                "id": f"{section}-{ordinal:03d}",
                "spec": relative,
                "line": number,
                "text": body,
                "table": is_table,
                "decision": sorted(set(DECISION_ID.findall(body))),
                "normative": sorted(
                    {match.group(1).lower() for match in NORMATIVE.finditer(body)}
                ),
            }
        )
    return out


VERDICTS = ("exact", "drift", "missing", "undocumented", "violation", "deferred", "unclear")
RISKS = ("money", "data loss", "security", "correctness", "cosmetic")


def _claims(root: Path) -> list[dict]:
    target = root / OUT_DIR / "claims.jsonl"
    if not target.exists():
        raise SystemExit(f"no claims at {target}; run extract first")
    return [json.loads(line) for line in target.read_text(encoding="utf-8").splitlines() if line]


def _section(claim: dict) -> str:
    return str(claim["id"]).split("-", 1)[0]


def shard(root: Path, count: int) -> int:
    """Split claims by spec section, round-robin, so one shard has whole sections.

    Section boundaries are kept whole, so two agents never read the same spec section.
    """
    if count < 1:
        raise SystemExit("--count must be 1 or more")
    claims = _claims(root)
    sections: list[str] = []
    for claim in claims:
        if not sections or sections[-1] != _section(claim):
            sections.append(_section(claim))
    # Deterministic round-robin by section order.
    buckets: list[list[dict]] = [[] for _ in range(count)]
    for index, section in enumerate(sections):
        target = index % count
        buckets[target].extend(claim for claim in claims if _section(claim) == section)
    out_dir = root / OUT_DIR / "shards"
    out_dir.mkdir(parents=True, exist_ok=True)
    for index, bucket in enumerate(buckets, 1):
        path = out_dir / f"input-{index}.jsonl"
        with path.open("w", encoding="utf-8") as handle:
            for claim in bucket:
                handle.write(json.dumps(claim, sort_keys=True) + "\n")
        sections_here = sorted({_section(claim) for claim in bucket})
        print(
            f"WROTE {path} ({len(bucket)} claims, sections {', '.join(sections_here)})",
            file=sys.stderr,
        )
    return 0


def merge(root: Path) -> int:
    """Validate every verdict file, then write matrix.md in spec order."""
    claims = _claims(root)
    by_id = {claim["id"]: claim for claim in claims}
    shard_dir = root / OUT_DIR / "shards"
    verdicts: dict[str, dict] = {}
    problems: list[str] = []
    for path in sorted(shard_dir.glob("verdict-*.jsonl")):
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if not line.strip():
                continue
            try:
                row = json.loads(line)
            except ValueError as exc:
                problems.append(f"{path.name}:{number}: bad json ({exc})")
                continue
            claim_id = str(row.get("id") or "")
            if claim_id not in by_id:
                problems.append(f"{path.name}:{number}: unknown claim id {claim_id!r}")
                continue
            if claim_id in verdicts:
                problems.append(f"{path.name}:{number}: duplicate verdict for {claim_id}")
                continue
            verdict = str(row.get("verdict") or "")
            if verdict not in VERDICTS:
                problems.append(f"{path.name}:{number}: bad verdict {verdict!r}")
                continue
            anchor = str(row.get("anchor") or "").strip()
            if not anchor and verdict not in {"missing", "deferred", "unclear"}:
                problems.append(f"{path.name}:{number}: {claim_id} has no anchor")
                continue
            risk = str(row.get("risk") or "").strip()
            if risk and risk not in RISKS:
                problems.append(f"{path.name}:{number}: bad risk {risk!r}")
                continue
            verdicts[claim_id] = {
                "id": claim_id,
                "verdict": verdict,
                "anchor": anchor or "-",
                "evidence": str(row.get("evidence") or "").strip(),
                "risk": risk or "cosmetic",
                "amendment": str(row.get("amendment") or "").strip(),
            }
    missing = [claim["id"] for claim in claims if claim["id"] not in verdicts]
    if missing:
        problems.append(f"{len(missing)} claims have no verdict: {', '.join(missing[:10])}")
    if problems:
        print("MERGE FAILED", file=sys.stderr)
        for problem in problems:
            print(f"  {problem}", file=sys.stderr)
        return 1
    counts = {verdict: 0 for verdict in VERDICTS}
    rows_in_order: list[dict] = []
    for claim in claims:
        row = verdicts[claim["id"]]
        counts[row["verdict"]] += 1
        rows_in_order.append({**row, "spec": claim["spec"], "line": claim["line"], "text": claim["text"]})
    total = len(rows_in_order)
    summary = " · ".join(f"{verdict} {counts[verdict]}" for verdict in VERDICTS if counts[verdict])
    ranked = sorted(
        (row for row in rows_in_order if row["verdict"] in {"violation", "drift", "missing"}),
        key=lambda row: (RISKS.index(row["risk"]), row["id"]),
    )
    lines = [
        "# Compliance matrix",
        "",
        f"claims {total}",
        "",
        summary,
        "",
        "## Top risks",
        "",
    ]
    for row in ranked[:10]:
        lines.append(f"- {row['risk']}: {row['id']} {row['verdict']} — {row['evidence'] or row['anchor']}")
    if not ranked:
        lines.append("- none")
    lines += [
        "",
        "## Matrix",
        "",
        "| Claim | Spec | Verdict | Anchor | Evidence |",
        "|---|---|---|---|---|",
    ]
    for row in rows_in_order:
        text = str(row["text"]).replace("|", "\\|")
        if len(text) > 120:
            text = text[:117] + "…"
        lines.append(
            f"| {row['id']} {text} | {row['spec']}:{row['line']} | {row['verdict']} | "
            f"{row['anchor']} | {row['evidence']} |"
        )
    target = root / OUT_DIR / "matrix.md"
    target.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"WROTE {target} ({total} rows)", file=sys.stderr)
    print(summary)
    return 0


def profile_path(root: Path) -> Path:
    return root / OUT_DIR / "profile.json"


def profile_data(root: Path) -> dict:
    path = profile_path(root)
    if path.exists():
        try:
            return json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            return {}
    return {}


def extract(root: Path) -> int:
    out_dir = root / OUT_DIR
    out_dir.mkdir(parents=True, exist_ok=True)
    data = profile_data(root)
    spec = [root / name for name in (data.get("spec") or [])] or candidates(root)
    total = 0
    target = out_dir / "claims.jsonl"
    seen: set[str] = set()
    with target.open("w", encoding="utf-8") as handle:
        for path in spec:
            if not path.exists():
                print(f"SKIP missing spec {path}", file=sys.stderr)
                continue
            for claim in claims_for(path, root):
                if claim["id"] in seen:
                    continue
                seen.add(claim["id"])
                handle.write(json.dumps(claim, sort_keys=True) + "\n")
                total += 1
    print(f"WROTE {target} ({total} claims)", file=sys.stderr)
    return 0


def stats(root: Path) -> int:
    target = root / OUT_DIR / "claims.jsonl"
    if not target.exists():
        print(f"no claims at {target}; run extract first", file=sys.stderr)
        return 1
    per_section: dict[str, int] = {}
    per_word: dict[str, int] = {}
    total = 0
    with target.open(encoding="utf-8") as handle:
        for line in handle:
            claim = json.loads(line)
            total += 1
            section = str(claim["id"]).split("-", 1)[0]
            per_section[section] = per_section.get(section, 0) + 1
            for word in claim.get("normative") or []:
                per_word[word] = per_word.get(word, 0) + 1
    print(f"claims {total}")
    for section, count in sorted(per_section.items()):
        print(f"  section {section:>8}  {count}")
    for word, count in sorted(per_word.items(), key=lambda item: -item[1]):
        print(f"  word {word:>12}  {count}")
    return 0


def main(argv: list[str]) -> int:
    if len(argv) < 2 or argv[1] not in {"profile", "extract", "shard", "merge", "stats"}:
        print(__doc__ or "usage: spec-claims.py {profile|extract|stats} [root]", file=sys.stderr)
        return 1
    command = argv[1]
    root = Path(argv[2] if len(argv) > 2 else ".").resolve()
    if not root.is_dir():
        print(f"not a directory: {root}", file=sys.stderr)
        return 2
    if command == "shard":
        count = 4
        if "--count" in argv:
            count = int(argv[argv.index("--count") + 1])
        return shard(root, count)
    if command == "merge":
        return merge(root)
    if command == "profile":
        data = profile(root)
        if not data["spec"]:
            print("no spec candidate found", file=sys.stderr)
            return 1
        path = profile_path(root)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n", encoding="utf-8")
        print(f"WROTE {path}", file=sys.stderr)
        return 0
    if command == "extract":
        return extract(root)
    return stats(root)


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
