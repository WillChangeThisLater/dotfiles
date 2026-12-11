#!/bin/sh
# usage: list.sh
#
# Purpose: Print the panes that need help, one per line: blocked first, then
#          waiting, then ack. Inside each tier, the oldest mark is first.
#          A pane needs help when its @help option is set to
#          "<tier>|<HH:MM>|<reason>".
# Output:  <pane_id><TAB><time, bold>  <reason>  <session:window, dim>
# Deps:    tmux, awk, sort
# CWD:     any.
tmux list-panes -a -f '#{@help}' -F '#{@help}|#{pane_id}|#{session_name}:#{window_index}' |
  awk -F'|' '{ rank = ($1 == "blocked") ? 1 : ($1 == "waiting") ? 2 : 3; print rank "|" $0 }' |
  sort -t'|' -k1,1n -k3,3 |
  awk -F'|' -v max=34 '{
    r = $4; if (length(r) > max) r = substr(r, 1, max - 1) "…"
    printf "%s\t\033[1m%s\033[0m  %-" max "s  \033[2m%s\033[0m\n", $5, $3, r, $6
  }'
