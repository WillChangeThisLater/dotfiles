#!/usr/bin/env bash
# pane-agent.sh: hand the contents of a tmux pane to a headless pi agent.
#
# Purpose:   prefix + a opens a popup that runs this script with no args. It
#            asks what you want, captures the pane, then starts itself again
#            with --run in a background tmux window named "agent" in the
#            tmux-agent session. That copy renders pane-agent.prompt.md into the
#            agent's system prompt and runs `pi -p` with the capture on stdin.
#
#            When the agent finishes, the script marks the agent pane in the
#            "needs help" menu (notify/mark.sh). Type a follow-up and press
#            enter to continue the same session, or press enter on an empty
#            line to close.
#
#            Everything for a run is kept under /tmp/pane-agent:
#              prompts/<run>.md   the rendered system prompt
#              context/<run>.txt  the pane capture
#              logs/<run>.log     the agent's output
#
# Usage:     pane-agent.sh          (normally through the tmux binding)
#            pane-agent.sh --run ...
#
# Deps:      tmux, pi, envsubst (gettext), uuidgen
# CWD:       any. The agent runs in the captured pane's directory.
set -euo pipefail

root=/tmp/pane-agent
history_lines=2000
agent_session=tmux-agent
notify_dir="$HOME/.tmux/scripts/notify"

if [[ "${1:-}" != "--run" ]]; then
  # popup mode. "current pane" is the pane you were in when you opened the popup
  # tab-separated so paths with spaces survive
  IFS=$'\t' read -r pane_id dir pane_command alternate_screen < <(tmux display-message -p \
    $'#{pane_id}\t#{pane_current_path}\t#{pane_current_command}\t#{alternate_on}')

  read -r -p "what do you want to do? " ask
  [[ -z "$ask" ]] && exit 0

  run=$(date +%Y%m%d-%H%M%S)
  mkdir -p "$root"/{prompts,context,logs}
  # -J joins wrapped lines, -S includes that many lines of scrollback
  tmux capture-pane -p -J -S "-$history_lines" -t "$pane_id" > "$root/context/$run.txt"
  # pi prepends stdin to the first prompt with no separator, so add one
  printf '\n\n---\n\n' >> "$root/context/$run.txt"

  # agents run in their own session, so they stay out of the window list.
  # the session closes with its last agent, so make it again when it is gone.
  # "=" matches the session name exactly. with several args, tmux runs the
  # command directly, so no shell quoting
  cmd=("$0" --run "$run" "$ask" "$pane_id" "$pane_command" "$alternate_screen")
  if tmux has-session -t "=$agent_session" 2>/dev/null; then
    tmux new-window -d -t "=$agent_session:" -n agent -c "$dir" "${cmd[@]}"
  else
    tmux new-session -d -s "$agent_session" -n agent -c "$dir" "${cmd[@]}"
  fi
  exit 0
fi

# agent mode, running in the background "agent" window
run=$2 ask=$3 pane_id=$4 pane_command=$5 alternate_screen=$6
prompt=$root/prompts/$run.md context=$root/context/$run.txt log=$root/logs/$run.log

PANE_ID=$pane_id PANE_COMMAND=$pane_command DIR=$PWD \
ALTERNATE_SCREEN=$alternate_screen HISTORY_LINES=$history_lines \
STARTED=$(date '+%Y-%m-%d %H:%M') \
  envsubst '$PANE_ID $PANE_COMMAND $DIR $ALTERNATE_SCREEN $HISTORY_LINES $STARTED' \
  < "$(dirname "$0")/pane-agent.prompt.md" > "$prompt"

# a fixed session id, so follow-ups can reopen this conversation
session=$(uuidgen | tr 'A-Z' 'a-z')

echo "ask: $ask"
echo "run: $root/{prompts,context,logs}/$run.*"
echo "session: $session"
echo "---"

# first turn gets the pane capture on stdin. follow-ups resume the session and
# get no stdin. the capture is already in the conversation.
# --approve trusts project-local files (AGENTS.md, skills). pi has no
# permission prompts, so no skip-permissions flag is needed.
args=(--session-id "$session" --name "pane agent $run" --approve --append-system-prompt "$prompt")
input=$context
while :; do
  if pi -p "$ask" "${args[@]}" < "$input" 2>&1 | tee -a "$log"; then
    "$notify_dir/mark.sh" waiting "agent done: $ask" || true
  else
    "$notify_dir/mark.sh" blocked "agent failed: $ask" || true
  fi

  echo "---"
  read -r -p "follow up (enter to close): " ask
  "$notify_dir/clear.sh" || true
  [[ -z "$ask" ]] && break
  printf '\n> %s\n' "$ask" >> "$log"
  echo "---"
  args=(--session "$session" --approve)
  input=/dev/null
done
