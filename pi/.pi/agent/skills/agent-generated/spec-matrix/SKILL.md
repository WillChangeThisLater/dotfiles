---
name: spec-matrix
description: "Use this skill when a repository has a spec and code, and you must know which spec claims the code satisfies. The skill makes one row for each spec claim. Each row gives a verdict and a code anchor. Use it for these questions: are we spec compliant, where did the code drift, which spec parts have no code, which code has no spec. It does not write or edit the spec."
metadata:
  version: 0.1.0
license: MIT
---

# spec-matrix — code against spec, one claim at a time

A prose audit is easy to write. A reader cannot check it. A matrix is different. Each row
cites one spec line and one code anchor. Each verdict has one meaning.

The unit is a **claim**: one normative statement in the spec. One claim, one row.

## When to use

- The spec and the code have moved apart and you need to know where.
- A release is near and you need the gap list, not a story.
- A new agent needs to know what is real before it builds.
- Someone asks "are we spec compliant?" and wants a number and a table.

Do not use this skill to write or amend the spec. That is the spec owner's job. This
skill reports; it never edits the spec and never edits code.

## The five verdicts

| Verdict | Code | Meaning |
|---|---|---|
| `exact` | A1 | the spec says X. the code does X. the anchor proves it |
| `drift` | A1 | both exist, but a detail differs. state the difference in one line |
| `missing` | A2 | the spec says X. no code does X |
| `undocumented` | A3a | the code does X. the spec does not say X |
| `violation` | A3b | the code does Y. the spec says X. they contradict |

Two extra flags, not verdicts:

- `deferred` — the spec itself says this is not implemented. It is honest. Count it apart.
- `unclear` — the claim cannot be checked. This is a spec defect. List it for the owner.

`drift` and `violation` are not the same. Drift is a different detail. A violation is the
opposite behaviour. Do not mix them.

## Process

### 1. Profile the repo

Run this from the repo root. It finds the spec and the code roots and writes
`.spec-matrix/profile.json`. Check the result by hand before you continue.

```bash
python3 ~/.pi/agent/skills/agent-generated/spec-matrix/scripts/spec-claims.py profile .
```

If the profile is wrong, write `.spec-matrix/profile.json` by hand:

```json
{"spec": ["SPEC.md", "RUNNERS.md"], "code": ["src"], "tests": ["tests"],
 "exclude": ["*.terraform", "vendor"], "glossary": {"term": "definition"}}
```

### 2. Extract the claims

```bash
python3 ~/.pi/agent/skills/agent-generated/spec-matrix/scripts/spec-claims.py extract .
```

Output: `.spec-matrix/claims.jsonl`, one claim for each row. Do not invent claim ids and
do not renumber them. The ids are the join key for the whole matrix.

A claim is a line that does one of these:

- uses a normative word: must, shall, always, never, only, cannot, at most, at least, ≤, ≥
- is a table row under a spec section (rule tables are full of claims)
- starts with a code-shaped token: `D12`, `§4.1`, `armada.fleet.submit`

### 3. Build the matrix

For each claim, in file order:

1. Read the claim and the spec section around it. Do not read the claim alone.
2. Find the anchor. Use `grep -rn`, then read the file. An anchor is `path:line` or a
   test name. If you cannot find an anchor, the verdict is `missing`, not `unclear`.
3. Read enough of the anchor to decide. A function name is not proof. The branch, the
   condition, or the test assertion is proof.
4. Assign one verdict. Write one line of evidence.

**Evidence rules**

- One anchor is enough for `exact` when the anchor is a test that asserts the claim.
- For `drift`, name the differing detail: the value, the default, the field name.
- For `violation`, cite both sides: `SPEC.md:412` says X, `src/a.py:88` does Y.
- Never quote more than 20 words of code. Cite the line.

### 4. Find the undocumented code

The matrix above only covers what the spec claims. Walk the code for behaviour the spec
does not claim. Good places: CLI flags, error codes, config keys, retries, limits,
defaults. Each one is an `undocumented` row with a suggested one-line spec amendment.

### 5. Report

Write `.spec-matrix/matrix.md`:

```markdown
| Claim | Spec | Verdict | Anchor | Evidence |
|---|---|---|---|---|
| D12 attempt never increments | SPEC.md:1180 | exact | src/fleet.py:221 | test_fleet.py:87 asserts no increment |
| snapshot every 30 s | SPEC.md:330 | drift | src/worker.py:28 | constant is 30.0. spec says 30, §6 says 60 |
```

Then a summary block at the top: counts per verdict, the count of `unclear`, and the top
five by risk. Risk is one of: money, data loss, security, correctness, cosmetic.

Keep the table in spec order. Do not sort by verdict. A reader walks the spec.

## Hard rules

1. Do not edit the spec. Report only.
2. Do not edit code. This is an audit.
3. No anchor means no verdict. `missing` is a verdict. `looks fine` is not a verdict.
4. Keep the strength of each hedge. If the spec says "may", the verdict is about "may".
5. `deferred` is not `missing`. If the spec says "not implemented", use `deferred`.
6. A test is the strongest anchor. Use an asserting test before a function body.
7. Do not change claim ids. Other tools join on them.

## Scripts

| Script | Does |
|---|---|
| `scripts/spec-claims.py profile [root]` | find the spec and code roots. writes `.spec-matrix/profile.json` |
| `scripts/spec-claims.py extract [root]` | write `.spec-matrix/claims.jsonl` with stable ids |
| `scripts/spec-claims.py stats [root]` | counts per spec section and per normative word |

`scripts/README.md` explains how to add a script.

## Output format

Default: write `.spec-matrix/matrix.md`. Then print a short summary:

```
exact 32 · drift 5 · missing 11 · undocumented 6 · violation 6 · deferred 4 · unclear 2
top risk: missing auth for local mode (security)
```
