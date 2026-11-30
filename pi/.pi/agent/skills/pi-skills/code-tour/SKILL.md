---
name: code-tour
description: Walk me through a codebase in neovim, one waypoint at a time, using a quickfix "tour" file I flip through with ]q / [q in a tmux pane. Use when I ask to be walked through code, shown how a system works end to end, or taught a codebase in neovim.
---

# Code tour

I read the code in neovim and you explain it. The tour is a quickfix list: one entry per
waypoint (`file:line:note`). I step through it with `]q` / `[q`, or jumps with `:cc N`.
I drive. You explain the stop I am on, answer my questions, and correct my understanding.

## How you communicate

- When I restate something ("so this is X?"), your first word is **Yes** or **No**. Never "close", "mostly right" or "partly". If any part is wrong, say No and name that part.
- Correct only what I actually claimed. Don't argue with a stronger version of what I said.
- If I ask something the code can answer, read the code, then answer. Don't guess.

Also load the `tmux` skill (including `controls/nvim/CONTROLS.md` if it exists) and follow
it for every keystroke you send to nvim. If nvim controls do not exist yet, proceed with
cautious single-step send/capture loops and be extra conservative with mode changes.

## 1. Read before you build

Trace the real code path first, across every repo the tour touches, and confirm each line
number by reading the file. Ask what I already know before you pick the stops.

### Research the "why" before the tour starts

I want to know why the code is the way it is, not just what it does. Once the stops are picked
and before you launch nvim, spawn **one subagent per stop**, all in a single message so they run
in parallel (use the `subagents` skill). Each one does the git archaeology for its stop:

- Blame the stop's lines and follow them back through refactors, moves and reformats to the
  commit that first introduced the behavior.
- Read the full commit message, the PR (body and review comments, via `gh`) and any Jira ticket
  it references.
- Report the origin (sha, date, author, PR, ticket), short verbatim quotes of any stated reason,
  and its own inference labeled as inference. If no source gives a reason, it says "No stated
  reason found". It never invents one.

Write the shared instructions to one brief file in the tour folder and point each agent at it,
so each prompt only has to name its stop. Save the results next to `tour.qf`, spot-check the
surprising claims yourself, and work the "why" into each stop as you explain it.

## 2. Build the tour file

Keep each tour in its own folder under `~/repos/tours/`, named `YYYY-MM-DD-<topic>`
(e.g. `2026-11-18-pcq-spotlight-gotchas`). Don't use the scratchpad (`/tmp`): it is emptied
on reboot (and on macOS lives under `/private/tmp`), and I want to come back to tours later.
Put everything for the tour there: research briefs and results, helper scripts, and any
checkouts of other revisions. The `tour/` subfolder holds a short symlink per repo and `tour.qf`.
Long absolute paths push the notes off the side of a narrow quickfix window, so use the short
names:

```bash
D=~/repos/tours/$(date +%F)-<topic>; T=$D/tour; mkdir -p $T
ln -sfn ~/repos/ai-precomputed-queries $T/pcq
ln -sfn ~/repos/ai-roster-view-generation $T/rg
```

`tour.qf` holds one waypoint per line, in **execution order**: a caller comes before the functions
it calls, and you step into a callee at the point where it's called. Don't show a helper and then
back out to its caller. If two stops run in the same order either way, pick the one that reads top
to bottom.

```
pcq/00_spotlight/lambda_function.py:111:W1 [ENTRY] spotlight uploaded; who gets notified next
rg/encounters/encounter_row.py:251:W9 [HAIRY] location = FIRST facility (spotlight checks ANY)
```

- Number every stop (`W1`…). I will say "W6" to you.
- Group stops into sections with a bracketed tag (`[ENTRY]`, `[QUALIFY]`, `[DATA]`, …), and tag
  the hard parts `[HAIRY]` so I know where to slow down.
- Each note is one line saying what to notice there. It is not the explanation.
- Waypoints can point at data files too (sample JSON, generated outputs), not just code.
- Size: about 10 stops per hour of tour. For a 2-hour tour, plan 20 to 25.

## 3. Launch it

Ask which pane to use, or split one off the tmux window you are running in. Launch nvim with the list already open.
Target panes by their ID (`%219`), which split-window prints. Index targets like `0:1.2` shift when panes open or close.

```bash
tmux split-window -h -d -t $TMUX_PANE -P -F '#{pane_id}' \
  "cd $T && nvim -q tour.qf +'copen 6' +'setlocal nowrap' +'wincmd p'"
```

Capture the pane to confirm it is on W1. Then tell me the controls once: `]q` next, `[q` back,
`:cc N` jumps to stop N.

## 4. One stop at a time

Don't open with a grand overview unless I ask for one. The whole idea here is to use `code-tour`
to build my understanding one piece at a time. Give me two or three sentences of orientation at most, then go to W1.

At each stop:
1. **Check where I am.** Capture the pane and confirm the file and line before you talk.
2. **Explain**, in about 15 lines:
   - **What it is.** One or two sentences.
   - **Why it's on the tour.** What it shows about the system.
   - **Why it's like this.** The history from the research: who added it, what problem they
     were solving, and whether the quirk was deliberate or accidental.
   - **What to watch.** One to three specific lines or names, by line number.
3. **Hand it back.** End with "`]q` for W(N+1) when you're ready." Then stop and wait.

When I say "continue", advance nvim to the next waypoint for me: confirm the pane is in NORMAL
mode, jump with `:cc N+1` (an Ex command, so follow the nvim controls' three steps), capture to
confirm you landed on W(N+1), then explain it. Always navigate by explicit stop number, never with
`]q` / `[q`: those move relative to the quickfix pointer, which may not be where you think it is.

I often think out loud while I read, sometimes using speech to text. Treat each restatement as a check of my
understanding: answer Yes or No, then fix the wrong part. If something sounds confusing or garbled, say so.

## 5. Side quests

- **See it run.** If I want to see live values (say "a breakpoint after X"), use pane 2.
  Don't edit the repo. Write a wrapper script that imports the module and stubs the next call
  so it drops into `pdb` and then raises. The real code runs untouched up to that point.
- **Show something.** Open sample inputs and outputs, run code with breakpoints, etc. in a separate pane from neovim. Give it a title (`select-pane -T`) so I can spot it, but keep targeting it by ID.
- **Never write PHI to disk.** Use fake IDs, or read real data into memory only.
- Once the side quest is done, close the pane.

## 6. Recovery and progress

- If nvim gets into a weird state, send `Escape` and confirm the pane shows NORMAL. Then reload:
  `:cd <T> | cgetfile tour.qf | cc N`.
- If I skip a stop, follow me. Don't walk me back to the ones I skipped.
- Keep `tour/progress.md` up to date: the current stop, what I now understand, and any open
  questions. Use it to answer "where were we", and to pick the tour back up after a context
  compaction.
- If a correction turns up a mistake in a note, fix `tour.qf` and reload it.

## Lessons learned / open items

- Ported from `~/Documents/hdai-skills/CODE_TOUR.md` (2026-11-30). The original referenced a
  `how-to-talk` skill and `~/.claude/skills/tmux/controls/nvim/CONTROLS.md`; neither exists
  in the pi skills tree yet, so the communication rules were inlined above and the nvim
  controls reference was made conditional.
- **TODO: generate `controls/nvim/CONTROLS.md`** under the tmux skill (spin up nvim in a
  pane, probe it, write agent-authored controls per the tmux skill's Controls section).
