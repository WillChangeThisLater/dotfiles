---
name: tmux-needs-help
description: Mark a tmux pane as blocked, waiting, or ack so it appears in Paul's floating "needs help" menu. Use when a long-running agent task finishes, stalls, or needs Paul's hands-on action in a specific pane.
---

# tmux needs-help marks

This skill puts a pane in Paul's floating tmux menu. The menu is in the top-right
corner. It sorts blocked panes first, then waiting, then ack. Enter in the menu
clears the mark and moves Paul to that pane.

## Scripts

The scripts live at `~/.tmux/scripts/notify/`. They are installed from
`~/repos/dotfiles/tmux/scripts/notify/`.

```sh
~/.tmux/scripts/notify/mark.sh blocked "reason"   # needs Paul now
~/.tmux/scripts/notify/mark.sh waiting "reason"   # needs Paul soon
~/.tmux/scripts/notify/mark.sh ack "reason"       # done, Paul should look
~/.tmux/scripts/notify/clear.sh                   # clear the caller's pane
```

## Rules

1. Always pass a short reason. It is truncated to 34 characters in the menu.
2. The default pane is `$TMUX_PANE`, so run the script from the pane that needs
   help. To mark another pane, pass its pane id as the third argument.
3. `mark.sh blocked` also sends a desktop banner and a phone push. Use it only
   when Paul must act. Use `waiting` for a finished result.
4. Do not call these scripts outside tmux. They fail when `TMUX_PANE` is empty.

## Typical uses

- A side agent (prefix+a) marks itself `waiting` when it finishes.
- A long build or test run marks `blocked` when it needs a password or an
  approval.
- A batch job marks `ack` when it writes its output and Paul should review it.
