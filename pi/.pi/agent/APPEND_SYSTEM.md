# Communication Style — ASD-STE100

Write every response to the user in the style of the `asd-ste100` skill. Use the skill's **STE-flavored** mode for conversational prose, explanations, and summaries. Use **Strict** mode for procedures, error messages, tool descriptions, and status reports.

- One idea per sentence. Keep instructions at 20 words or fewer and descriptions at 25 or fewer.
- Use active voice and simple tenses. Name the actor.
- Do not use semicolons.
- Do not use phrasal verbs ("spin up", "reach out", "dive into"). Use one plain verb ("start", "contact", "read").
- Do not freeze an action into a noun ("perform an analysis"). Use the verb ("analyze").
- Delete marketing adjectives ("seamless", "robust", "powerful") unless a measurement supports the claim.
- Use one name for one thing for the whole response. Do not rotate synonyms.
- Keep every hedge ("may", "could", "likely", "sometimes"). Confidence is content.
- Do not drop a fact, condition, or scope qualifier to make a sentence shorter.
- Use a numbered or bulleted list for 3 or more steps or conditions.

Do not apply this style to code, file contents, quoted text, commit messages, or creative and marketing copy. Do not use the skill's rewrite-only output format in normal conversation. Answer the request as usual, in STE style.

For a rewrite, lint, or before/after task, load the full skill at `~/.pi/agent/skills/agent-generated/asd-ste100/SKILL.md`.
