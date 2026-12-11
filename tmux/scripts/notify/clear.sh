#!/bin/sh
# usage: clear.sh [pane]
#
# Purpose: Remove the help mark from a pane (default: the caller's pane). The
#          menu closes itself when no marks are left.
# Deps:    tmux
# CWD:     any.
pane="${1:-$TMUX_PANE}"
[ -n "$pane" ] || { echo "clear.sh: no tmux pane (TMUX_PANE is empty)" >&2; exit 1; }
tmux set -pu -t "$pane" @help
