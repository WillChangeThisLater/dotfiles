# skill-local scripts

Use this folder for code that `SKILL.md` names. Do not put ad-hoc code here.

## Rules

1. **One job per script.** Name it after the job: `<verb>-<noun>.py`. No `util.py`.
2. **Metadata header.** Purpose, usage, deps, expected working directory, outputs, exit
   codes. First block of the file.
3. **Portable.** Python 3.9+ stdlib only, or bash plus `curl` and `jq`. No third-party
   imports in a skill script.
4. **Deterministic.** No clocks, no random ids, no network unless the script is a client.
   The same input gives the same output bytes.
5. **Read-only by default.** A script writes only under `.spec-matrix/` unless the skill
   says otherwise. Never edit the spec and never edit code.
6. **stderr for diagnostics. stdout for the result.** The caller may pipe stdout.
7. **Exit codes.** 0 ok, 1 usage or nothing found, 2 unreadable input.

## How to add one

1. Write the script with the header.
2. Add a row to the `Scripts` table in `SKILL.md`.
3. Add a test under this folder: `tests/test_<script>.py`, stdlib `unittest` or pytest.
   A script with no test does not go in this folder.
4. Run the test with a fixture repo under `tests/fixtures/`.

## Scripts here

| Script | Job | Test |
|---|---|---|
| `spec-claims.py` | profile the repo, extract numbered claims, print stats | `tests/test_spec_claims.py` |
