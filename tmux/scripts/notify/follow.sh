#!/bin/sh
# usage: follow.sh [session]
#
# Purpose: Put the menu in the current window of a session (default: the
#          client's session). A floating pane belongs to one window, so the
#          session-window-changed hook runs this each time a window changes. It
#          closes the old menu and opens a new one, but only if a pane needs
#          help.
# Deps:    tmux 3.8+ (new-pane), fzf, awk, sort
# CWD:     any.
D=$(cd "$(dirname "$0")" && pwd)
# Targets use "$s:" because a bare "0" means window 0 of the caller's session,
# not the session named "0".
s="${1:-$(tmux display -p '#{client_session}')}"
[ -z "$s" ] && s=$(tmux display -p '#{session_name}')
for p in $(tmux list-panes -s -t "$s:" -f '#{==:#{pane_title},needs help}' -F '#{pane_id}'); do tmux kill-pane -t "$p"; done
[ -z "$("$D/list.sh")" ] && exit 0
w=$(tmux display -p -t "$s:" '#{window_width}')
tmux new-pane -d -A -t "$s:" -x 60 -y 7 -X $((w - 62)) -Y 1 -T 'needs help' "$D/menu.sh"
