#!/bin/sh
# usage: mark.sh blocked|waiting|ack "reason" [pane]
#
# Purpose: Mark a pane (default: the caller's pane) as needing help, and open
#          the menu if it is closed. A blocked mark also sends a desktop banner
#          and a phone push, because Paul may be away from the terminal.
# Deps:    tmux, notify-send (optional), notify-blocked skill (optional)
# CWD:     any.
D=$(cd "$(dirname "$0")" && pwd)
case "$1" in blocked|waiting|ack) ;; *) echo "usage: mark.sh blocked|waiting|ack \"reason\" [pane]" >&2; exit 2 ;; esac
pane="${3:-$TMUX_PANE}"
[ -n "$pane" ] || { echo "mark.sh: no tmux pane (TMUX_PANE is empty)" >&2; exit 1; }
reason=$(printf '%s' "$2" | tr '|\n' '/ ')
tmux set -p -t "$pane" @help "$1|$(date +%H:%M)|$reason" || exit 1
s=$(tmux display -p '#{client_session}' 2>/dev/null || true)
[ -z "$s" ] && s=$(tmux display -p '#{session_name}')
[ -z "$(tmux list-panes -s -t "$s:" -f '#{==:#{pane_title},needs help}' -F x)" ] && "$D/follow.sh" "$s"

if [ "$1" = blocked ]; then
  where=$(tmux display -p -t "$pane" '#{session_name}:#{window_index}')
  full=$(tmux display -p -t "$pane" '#{session_name}:#{window_index}.#{pane_index}')

  # desktop banner (X11 or Wayland)
  if command -v notify-send >/dev/null 2>&1 && [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    notify-send -u critical "Blocked in $where" "$reason" >/dev/null 2>&1 || true
  fi

  # phone push through the notify-blocked skill
  ntfy="$HOME/.pi/agent/skills/agent-generated/notify-blocked/scripts/notify-blocked.sh"
  if [ -x "$ntfy" ]; then
    "$ntfy" -m "$reason (tmux $full)" -t "$full" -s "BLOCKED in $where" >/dev/null 2>&1 || true
  fi
fi
exit 0
