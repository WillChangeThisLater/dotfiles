"""Tests for spec-claims.py. stdlib unittest, run from the scripts folder."""

from __future__ import annotations

import json
import subprocess
import sys
import textwrap
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "spec-claims.py"


def run(*args: str, cwd: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        [sys.executable, str(SCRIPT), *args],
        cwd=cwd,
        capture_output=True,
        text=True,
        check=False,
    )


class SpecClaimsTest(unittest.TestCase):
    def setUp(self) -> None:
        self.root = Path(self.enterContext(__import__("tempfile").TemporaryDirectory()))
        (self.root / "SPEC.md").write_text(
            textwrap.dedent(
                """\
                # Spec

                ## 4.1 Inline prompts

                A producer event must carry a prompt or a prompt_ref.

                | Rule | Note |
                |---|---|
                | D12 | attempt never increments |
                | snapshot | 30 s interval |

                ```text
                this must not be a claim
                ```

                ## 6 Snapshots

                - The worker writes a snapshot every 30 s.
                - Something with no normative word here.
                """
            ),
            encoding="utf-8",
        )
        (self.root / "src").mkdir()

    def test_profile_finds_the_spec(self) -> None:
        result = run("profile", ".", cwd=self.root)
        self.assertEqual(result.returncode, 0, result.stderr)
        data = json.loads((self.root / ".spec-matrix" / "profile.json").read_text())
        self.assertEqual(data["spec"], ["SPEC.md"])

    def test_extract_writes_stable_ids_and_skips_fences(self) -> None:
        self.assertEqual(run("profile", ".", cwd=self.root).returncode, 0)
        result = run("extract", ".", cwd=self.root)
        self.assertEqual(result.returncode, 0, result.stderr)
        claims = [
            json.loads(line)
            for line in (self.root / ".spec-matrix" / "claims.jsonl").read_text().splitlines()
        ]
        ids = [claim["id"] for claim in claims]
        self.assertEqual(ids, sorted(ids))
        self.assertEqual(len(ids), len(set(ids)))
        texts = " ".join(claim["text"] for claim in claims)
        self.assertIn("must carry a prompt", texts)
        self.assertIn("D12", texts)
        self.assertNotIn("this must not be a claim", texts)
        self.assertTrue(any("30 s interval" in claim["text"] for claim in claims))

    def test_extract_is_deterministic(self) -> None:
        run("profile", ".", cwd=self.root)
        run("extract", ".", cwd=self.root)
        first = (self.root / ".spec-matrix" / "claims.jsonl").read_text()
        run("extract", ".", cwd=self.root)
        second = (self.root / ".spec-matrix" / "claims.jsonl").read_text()
        self.assertEqual(first, second)

    def test_stats_counts_claims(self) -> None:
        run("profile", ".", cwd=self.root)
        run("extract", ".", cwd=self.root)
        result = run("stats", ".", cwd=self.root)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertRegex(result.stdout, r"claims \d+")


if __name__ == "__main__":
    unittest.main()
