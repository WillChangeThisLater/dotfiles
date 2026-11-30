---
name: tmux
description: How to communicate with tmux panes
---

# Background
I will often want you to interact with tmux using the tmux cli.

  * "i am ssh'd into the pinephone at pane 0:1.0. use this pane for interacting with the pinephone"
  * "send a hello message to the pi agent running on ai:agents.2.

This skill explains what I mean when I say things like this.

# Target formats
There are two target formats, and each has exactly one job:

- **`session:window.pane`** (e.g. `skills:tmux.2`) is a *position*. Use it only to
  resolve what the user said and to show the user where a pane is. Never pass it to
  `send-keys` or `capture-pane`: if the user adds or kills a pane, the index can point
  at a different pane.
- **Pane ID `%N`** (e.g. `%7`) is a *specific pane*. It is unique across the tmux
  server and never changes while the pane exists. Every `send-keys` and `capture-pane`
  uses `-t %N`. If the pane is gone, tmux errors out instead of sending keys somewhere else.

Never pass a bare index (`-t 1`, `-t .1`). tmux resolves it against whatever window
the attached client is looking at.

# Init ritual (required)
When the user assigns a tmux target, you must resolve it to a pane ID, lock that pane ID, and echo it back before taking actions.

Required init steps:

1. **Resolve and lock active target**
   - Resolve the user's target to a pane ID, once:
     ```bash
     tmux display-message -p -t <session:window.pane> '#{pane_id}'
     ```
     (`display-message -t` with an explicit target is fine here; see "Self-reference" for why the no-target form is not.)
   - Lock that pane ID as the one active target.
   - Do not switch targets unless the user explicitly reassigns it.
2. **Echo target to yourself and user**
   - State: “Active tmux target: `%N` (currently `<session:window.pane>`)”.
3. **Capture starting state**
   - Run:
     ```bash
     tmux capture-pane -p -t <pane-id>
     ```
   - Summarize what is currently running / visible in that pane.
4. **Declare interaction scope**
   - State when you will use this target:
     - Any command intended for that remote box/device/agent.
     - Any follow-up reads (`capture-pane`) for those commands.
5. **Detect active interface and load controls**
   - Use the starting-state capture to identify the active interface in the target pane (e.g. `pi-agent`, `shell`, or another TUI).
   - First read `controls/README.md` for global control conventions.
   - If a matching controls file exists under `controls/<interface>/CONTROLS.md`, read it before complex interactions.
   - Briefly state which controls file you are using.
   - If no controls file exists, say so and proceed with cautious single-step send/capture loops.

Sticky-target rule:
- After init, all tmux interactions for that assigned system must use the locked pane ID.
- If a command would use a different pane ID, stop and ask for confirmation first.
- If tmux says the pane no longer exists, stop and ask the user. Do not re-resolve the old `session:window.pane` yourself; a different pane may be sitting at that position now.

## "Pane X" always means the CURRENT window

When the user says "use pane X" or "run in pane X" without specifying a window,
that pane is **always in the window you are currently running in**, e.g. if
you are in session 0 window 4, then "pane 1" means `0:4.1`, never `0:0.1`.
Even if the user used a pane in a different window earlier in the session, a
bare "pane X" reference defaults to the current window. If there is ambiguity,
ask, but the default is the current window. Once resolved, lock the pane ID as
the init ritual requires.  (Incident: sent subagent test
commands to 0:0.1 when the user was watching 0:4.1.)

## "Create a new pane" convention
When the user says "create a new pane" without specifying where, it is **implied the pane
is created in the existing window the agent is running in** (i.e. split the current window),
unless the user states otherwise. Deviating from this (e.g. creating a new window for
stable pane IDs or to avoid resizing the user's pane) is acceptable, but you must flag the
deviation at the time and offer to undo it — don't silently do something different from
what was asked.

## Targeting safety (mandatory — real incidents have damaged the human's sessions)

Never send keystrokes to a target you did not **verify in the same breath**. Both
rules below are absolute; convenience never justifies skipping them.

1. **Verify immediately before every `send-keys`.** The command that sends keys
   and the command that captures the pane's content must run together, and you
   must actually look at the capture before pressing Enter on the send. If the
   pane is not showing exactly what you expect (your shell, your prompt, your
   app), do not send. Panes get renamed, reused, and moved by the human while
   you work — a target verified 10 minutes ago is not verified.
2. **Never construct targets dynamically.** No chaining commands with `||`
   fallbacks, no grepping for window names to derive a target, no `-t` with a
   computed string. If `new-window` fails, STOP and diagnose — do not fall
   through to a different command. If you catch yourself writing
   `tmux send-keys -t $(some pipeline)`, stop entirely.
3. **Always target pane IDs** (`%N`), and re-verify pane content even then.
   A pane ID always points at the same pane, but the user may have quit the
   program in it and started something else.
4. **For throwaway test environments, create them in a session you own** (e.g.
   `tmux new-session -d -s my-test-env`), never as windows in the human's
   attached session, and drive them only via their pane IDs captured at creation.
5. If a send goes to the wrong pane anyway: tell the human immediately, exactly
   what text went where, so they can undo/interrupt. Do not silently retry.

## Self-reference / current-pane lookup
When the user gives a relative target (for example, just a pane index like `pane 2`), resolve it against your current tmux context first.

**To find your own pane**, use `$TMUX_PANE`:
```bash
echo "My pane: $TMUX_PANE"
# Then resolve to session:window.pane:
tmux list-panes -t $TMUX_PANE -F '#{session_name}:#{window_index}.#{pane_index} id=#{pane_id}'
```

`$TMUX_PANE` is set per-shell when the pane is created and does not change when the
user switches focus. It is the only reliable way to identify *your own* pane.

**Do NOT use `tmux display-message -p` for self-identification.** That command reports
the *currently focused* pane of the attached client — wherever the user is looking —
not the pane where your shell is running. If the user switches to a different window
while you're working, `display-message` will report *their* pane, not yours, and you
will misidentify your own location. (Incident: agent thought it was in window 1 because
the user had navigated there; created a pane in the wrong window.)

`display-message -p` is fine for discovering what the user is *looking at* (e.g. "which
pane does the user have focused?"), but never for answering "where am I?"

Once you know your own pane ID, resolve relative targets:
- If user says `pane Z`, assume `<your-session>:<your-window>.Z`
- If user says `window Y pane Z`, assume `<your-session>:Y.Z`

After resolving, lock the pane ID and echo both forms (“`%N` (currently `session:window.pane`)”) before sending keys.

### Known edge case: context drift
Pane IDs (`%N`) are stable for the lifetime of the pane, but the panes *around* yours
can be created, destroyed, or reindexed. A pane index (`.0`, `.1`) is not stable.

Therefore:
- Use `$TMUX_PANE` (not `display-message`) whenever you need your own location.
- Use pane IDs (like `%3`) for every `send-keys` and `capture-pane`.
- To tell the user where a pane is now, look up its current position from the ID:
  `tmux display-message -p -t %3 '#{session_name}:#{window_index}.#{pane_index}'`.

# Interacting with panes
Pane interaction is a fundamental part of tmux. There are two primitives `send-keys` and `capture-pane`. `send-keys` gives you the "write" side of the puzzle, `capture-pane` gives you the "read". Together you can do basically everything

## Echo-sentinel polling (for long-running commands)
When a command you sent may run for minutes (builds, installs, test suites), avoid fixed long `sleep`s. Instead, append an echo with a unique sentinel to the command, then poll:

```bash
tmux send-keys -t <pane-id> "nix build .# 2>&1 | tail -15; echo SENTINEL-qx7f2k-done" Enter
for i in $(seq 1 30); do
  sleep 10
  if tmux capture-pane -p -t <pane-id> | grep -q 'SENTINEL-qx7f2k-done'; then break; fi
done
```

Rules:
- **Use a NEW random sentinel every command** — grepping for a stale sentinel from a previous command matches old output and reports false completion.
- Poll in short intervals (5–10s) with a bounded loop, then capture and read the pane.
- This responds faster than fixed sleeps and can't be fooled by the human typing in the pane mid-run (they'd have to type the sentinel).


## Callback notification (for delegated work in another pane)
When you launch a long-running process in another pane (e.g. a `claude --print` agent run), you can chain a `tmux send-keys` back to your own pane so you get notified inline when it finishes — no polling needed:

```bash
tmux send-keys -t <other-pane-id> "claude --print -p '...' 2>&1 | tee output.txt; tmux send-keys -t $TMUX_PANE \"echo 'agent done'\" Enter" Enter
```

When the command in `<other-pane>` finishes, it sends `echo 'agent done'` to your pane, which surfaces as a user message in your conversation.

**This pattern requires user approval before use.** If the user is typing in your pane at the moment the callback fires, `send-keys` will inject text into the middle of their input. Always ask the user before setting up a callback to your own pane.

Example: interacting with a shell

```bash
# assume pane 0 in window 'tmux' in session 'skills' is running /bin/bash
# i have asked you to tell me what currently shows in the pane
# after you've done this, i've asked you to tell me what files exist in the current directory
# using 'ls'

# resolve the position i gave you to a pane ID, once. say it prints %7
tmux display-message -p -t skills:tmux.0 '#{pane_id}'

# capture content of the pane 
tmux capture-pane -p -t %7
# sometimes you need to see more history
tmux capture-pane -p -t %7 -S -500

# run 'ls' in the pane. this is done by literally sending "ls\n" to the pane
tmux send-keys -t %7 "ls" Enter
# see the result
tmux capture-pane -p -t %7
```

Example: interacting with pi agent

```bash
# i have asked you to interrupt the pi agent running at agents:pi.2. i've asked you to do this so you can
# introduce yourself. i've asked you to use the name 'bob'. i aksed you to both (a) ask for the agent's name
# and land on a communication protocol you can use for inter-agent comms

# resolve the position i gave you to a pane ID, once. say it prints %12
tmux display-message -p -t agents:pi.2 '#{pane_id}'

# interrupt the agent because i told you to
# wait a second to make sure the esc goes through
tmux send-keys -t %12 Escape
sleep 1

# clear any old prompt by entering backspace 10k times
tmux send-keys -t %12 -N 10000 BSpace

# give the agent your message
# need 'Enter' at the end to actually send the message
tmux send-keys -t %12 "hi. i am 'bob', a pi agent running on paul's system. i'd like you to tell me your name. then, let's figure out ..." Enter

# wait a little, then check response
# this is tricky, and <5> is subjective. if you don't see any visual change in the agent state
# one of at least two things might have happened
#
#   1. the agent is still processing the response and has not output anything. in this case nothing is wrong - the agent is just taking a long time
#   2. the agent is down and will never respond. this is more serious since it mean's the agent you were talking to is effectively dead
#
# there is no perfect answer for how to handle this. my advice is to poll the agent a few times (say, for up to 30 seconds) to see if state changes.
# if not, interrupt it and ask it explicitly for a status update
sleep 5
tmux capture-pane -p -t %12
```

What complicates this is that each interactive command you run will have its own CLI interface. For instance, bash will respond to
things like signals (ctrl+c, ctrl+z, etc) like you'd expect, but other programs might not.

The `bash` and `pi-agent` interfaces are relatively simple. `bash` is as you'd expected (newline delimited, use 'enter' to send commands).
`pi-agent` is a bit more complex. There are a few features in `pi-agent` I might ask you to play with that it's worth being aware of:

  * commands: `pi-agent` supports a bunch of custom commands. you can see a few pop up when you type just '/' (no enter)

    ```bash
    tmux send-keys -t %12 "/"
    tmux capture-pane -p -t %12 # a few commands should pop up
    tmux send-keys -t %12 -N 2 Down # navigate to the command you want using arrow keys, which in this case is down 2 from the top
    ```

    you can run a command using '/<command>' with Enter. for instance, to run the settings command:

    ```bash
    tmux send-keys -t %12 "/settings" Enter
    tmux capture-pane -p -t %12 # setting options should pop up
    ```

  * the menus `pi-agent` uses are interesting. you can actually search the menu by just typing the item
    you are looking for. for instance, this shows you all commands with 'auto' in them:

    ```bash
    # assume you are already in /settings
    # do NOT use enter here
    tmux send-keys -t %12 "resize"
    tmux capture-pane -p -t %12 # options should pop up
    ```

  * `Escape` will often get you from a sub menu to the home menu 

  * pi agent has a bunch of interesting options that i may ask you to work with (for instance, /tree and /resume). these have more complex menus
    you should let me know this is your first time using these commands and let me know that, even if you experiment around, you may need help

## Controls
Read `controls/README.md` first for global control conventions and maintenance expectations.

Some interfaces have custom control documentation that will help you interact with them. `pi-agent`, for instance,
has controls at `controls/pi-agent/CONTROLS.md`, and generic shell interactions are covered in `controls/shell/CONTROLS.md`. Neovim controls are planned at `controls/nvim/CONTROLS.md` but do not exist yet (needed by the `code-tour` skill) — until then, use cautious single-step send/capture loops for nvim.

These control interfaces are hard won. Usually I generate these by spinning up an agent in one pane and the CLI I want to generate controls for in
the other. I then prompt the agent do use tmux to "do things" in this CLI. I slowly guide the agent so it figures out how the CLI works. At some point,
the agent has generated enough internal knowledge that it can write documentation for other agents about how to use the CLI. While this documentation is
written by agents for agents, it should follow the general style and conventions of SKILL.md for consistency

## Provenance
- Body replaced 2026-11-30 with the content of `~/Documents/hdai-skills/TMUX.md` (newer revision of this same skill doc; adds target-formats doctrine, pane-ID-based init ritual, `$TMUX_PANE` self-lookup rule with incident notes, and the callback-notification pattern).
- The previous version's locking of `session:window.pane` positions as active targets was wrong (indices shift); see "Target formats" above.
- TODO: generate `controls/nvim/CONTROLS.md` (referenced by the `code-tour` skill).
