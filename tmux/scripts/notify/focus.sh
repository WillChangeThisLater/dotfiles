#!/bin/sh
# Purpose: Bound to prefix + H. Go into the menu of the current window, or back
#          to the last pane if the menu is already selected.
# Deps:    tmux
# CWD:     any.
if [ "$(tmux display -p '#{pane_title}')" = "needs help" ]; then
  tmux last-pane
else
  p=$(tmux list-panes -f '#{==:#{pane_title},needs help}' -F '#{pane_id}' | head -1)
  if [ -n "$p" ]; then tmux select-pane -t "$p"; else tmux display-message "nothing needs help"; fi
fi
