# ASD-STE100 Skill — Simplified Technical English for Agent Output

A pi skill that rewrites dense, ambiguous English into [ASD-STE100 Simplified Technical English](https://www.asd-ste100.org/) (STE) — the controlled-language standard the aerospace and defense industry built so aircraft maintenance instructions cannot be misread.

The skill points that discipline at a different reader: an **AI agent** parsing another agent's output, a tool description, an error message, or an inter-agent instruction, with no human in the loop to resolve ambiguity.

## Before / After

| Before | After |
|---|---|
| "This tool will attempt to synchronize state across the various backends that have been configured, and if a conflict is detected it may resolve it automatically depending on the strategy that has been set, or otherwise it will surface the conflict for manual review." | "The tool tries to synchronize state across the configured backends. If it finds a conflict, it reads the configured strategy. If the strategy allows automatic resolution, the tool may resolve the conflict without a user. If the tool does not resolve the conflict, it reports the conflict for manual review." |
| "An error may have occurred while processing your request due to a possible mismatch in the expected data format, which could be caused by an outdated client version." | "Your request may have failed. The cause may be a data format that does not match what the server expects. An outdated client can cause this mismatch. Check your client version." |

More examples, including illustrations of the official STE rules themselves, in [`examples/before-after.md`](examples/before-after.md).

## What It Does

1. Picks a mode. **Strict** covers procedures, error messages, and tool descriptions. **STE-flavored** covers READMEs, PR descriptions, and explanatory prose.
2. Flags rule violations sentence by sentence: passive voice, compound tenses, multi-instruction sentences, noun clusters, dropped words, long sentences, phrasal verbs, nominalization, semicolons, hedge stacks, and marketing adjectives.
3. Rewrites each flagged sentence without dropping any fact, condition, or scope qualifier. If compression would lose precision, it keeps the longer phrasing and flags the trade-off.
4. Outputs the rewritten text alone, plus a one-line `Kept as-is:` note when it deliberately left something unsimplified. Ask for "show the diff" to get a before/after rule table instead.

It does **not** reproduce ASD's official ~900-word approved dictionary. The standard is free to obtain but not free to redistribute: Issue 9 permits reproduction only with ASD's written authority, or by eight listed categories of organisation that this project does not belong to. The skill applies the underlying *principle* (plainest available word, used the same way every time) rather than checking against a fixed word list. For certified STE-compliant documentation, use the real standard.

Full rule summary and citations: [`references/writing-rules.md`](references/writing-rules.md).

## Install

This skill already lives in pi's user skill directory:

```text
~/.pi/agent/skills/agent-generated/asd-ste100/
```

Pi discovers it automatically. Run `/reload` in an active session, or `/skill:asd-ste100` to force-load it.

## Usage

Trigger with a request to simplify or clarify English text:

```
Disambiguate this tool description
Rewrite this error message so an agent can't misparse it
Apply ASD-STE100 to this instruction
```

Or paste text and ask pi to "disambiguate this" / "apply STE100 to this" / "reduce ambiguity in this output". You get the rewritten text back and nothing else. Add "show the diff" or "explain the changes" to see which rules were applied.

## Linter

`scripts/ste-lint.py` is a deterministic, stdlib-only linter for the structural rules. It checks semicolons, long sentences, phrasal verbs, nominalization, marketing adjectives, passive voice, compound tenses, synonym rotation, and dangling conjunctions in list items. It never flags hedges or modality — confidence is content.

```bash
python3 scripts/ste-lint.py FILE [FILE ...]
echo "text" | python3 scripts/ste-lint.py [--json]
python3 scripts/ste-lint.py --baseline 5 FILE      # tolerate existing violations
python3 scripts/ste-lint.py --disable passive-voice,present-perfect FILE
python3 scripts/ste-lint.py --selftest
```

Exit 1 when hard violations exceed `--baseline` (default 0). Advisory findings (passive voice, compound tenses) never fail the run. It is a regex heuristic with Markdown-aware handling of code spans, fences, tables, HTML blocks, and list items, not a full CommonMark parser. For the sentence-length check, a word is a whitespace-separated token with at least one letter or digit; inline code, list markers, blockquote markers, and bare punctuation are not words. It does not check noun-cluster length (that needs part-of-speech tagging) and only knows the phrasal verbs on its list.

The repo's own prose does not lint clean: the rule tables quote the patterns they forbid, and some sentences run long. Lint it with `python3 scripts/ste-lint.py --baseline 36 SKILL.md` and read the findings as examples, not defects.

## Scope

Built for: agent-to-agent messages, tool/function descriptions, error messages, system prompts, inter-agent instructions — any English text a machine or non-native reader has to parse without a human to ask.

Not built for: creative writing, marketing copy, or anything where voice and nuance are the point — STE is deliberately flat and literal by design.

One limit worth stating up front: this fixes the form of a text, not its substance. A paragraph with nothing to say comes out short, clean, and still empty.

## Provenance

Adapted for pi from [danyuchn/asd-ste100-skill](https://github.com/danyuchn/asd-ste100-skill) (MIT). Changes for pi: removed the Claude Code plugin manifest and npx/skills.sh install docs, rewrote this README for pi, and dropped the standalone linter edge-case fixture (covered by `--selftest`). The skill instructions, references, examples, and linter are upstream.

## Sources

- [ASD-STE100 official site](https://www.asd-ste100.org/)
- [ASD-STE100 — About STE](https://www.asd-ste100.org/about_STE.html)
- [ASD Europe — Simplified Technical English](https://www.asd-europe.org/standards-specifications/simplified-technical-english/)
- [Simplified Technical English — Wikipedia](https://en.wikipedia.org/wiki/Simplified_Technical_English)
- [TechScribe — ASD-STE100 Simplified Technical English](https://www.techscribe.co.uk/techw/asd-simplified-technical-english.htm)

## License

MIT — see [LICENSE](LICENSE).
