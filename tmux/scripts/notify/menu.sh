#!/bin/bash
# Purpose: The "needs help" menu. follow.sh runs it in a floating pane.
#          Enter (or a double-click) clears the mark and moves to the pane.
#          A background loop reloads the list every second, and closes this
#          pane when the list is empty.
# Deps:    tmux, fzf 0.60+ (--listen takes [ADDR:]PORT only), curl, awk
# CWD:     any.
D=$(cd "$(dirname "$0")" && pwd)
# fzf 0.60 and newer take a TCP port in --listen. They do not take a unix
# socket path. Pick a free port that stays the same for this menu process.
port=""
for i in $(seq 0 50); do
  p=$(( 20000 + (($$ + i) % 20000) ))
  if ! (exec 3<>"/dev/tcp/127.0.0.1/$p") 2>/dev/null; then port=$p; break; fi
done
[ -n "$port" ] || { echo "menu.sh: no free TCP port" >&2; exit 1; }
( while sleep 1; do
    if [ -z "$("$D/list.sh")" ]; then tmux kill-pane -t "$TMUX_PANE"; exit; fi
    curl -s -XPOST "http://127.0.0.1:$port" -d "reload-sync($D/list.sh)" >/dev/null 2>&1
  done ) &
trap 'kill $!' EXIT
go="execute-silent(tmux set -pu -t {1} @help; tmux switch-client -t {1})+reload-sync($D/list.sh)"
while :; do
  "$D/list.sh" | fzf --listen="127.0.0.1:$port" --ansi --delimiter='\t' --with-nth=2 --layout=reverse \
    --no-input --no-info --no-scrollbar --header=' needs help' --pointer='›' \
    --color='header:bold,pointer:bright-red,bg+:-1' --highlight-line \
    --bind "enter:$go,double-click:$go,esc:ignore"
done
