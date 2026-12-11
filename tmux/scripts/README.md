# tmux scripts

These scripts support the tmux config at `../.tmux.conf`. `home.nix` links this
directory to `~/.tmux/scripts`.

## Files

- `pane-agent.sh` — `prefix + a`. Capture the current pane, ask what to do, and
  run a headless pi agent in the background `tmux-agent` session.
- `pane-agent.prompt.md` — system prompt template for `pane-agent.sh`. Rendered
  with `envsubst`.
- `notify/mark.sh` — mark a pane as `blocked`, `waiting`, or `ack`. A `blocked`
  mark also sends a desktop banner and a phone push.
- `notify/clear.sh` — remove a mark.
- `notify/list.sh` — list marked panes, most urgent first.
- `notify/follow.sh` — move the floating menu to the current window (tmux hook).
- `notify/focus.sh` — `prefix + H`. Enter or leave the menu.
- `notify/menu.sh` — fzf menu shown in the floating pane. `follow.sh` runs it.
- `wifi_signal.sh`, `batt_icon.sh` — status-bar segments.

## Requirements

- tmux 3.8 or newer for the floating menu (`new-pane`).
- `pi` on `PATH` for `pane-agent.sh`.
- `fzf` 0.60 or newer (`--listen` takes a TCP port, not a unix socket path),
  `curl`, `envsubst`, `uuidgen`.
- Optional: `notify-send` (desktop banner), `upower` (battery icon), the
  `notify-blocked` pi skill (phone push).

## Test

```sh
bash -n pane-agent.sh
for f in notify/*.sh; do sh -n "$f"; done
~/.tmux/scripts/notify/mark.sh waiting "test reason"
~/.tmux/scripts/notify/list.sh
~/.tmux/scripts/notify/clear.sh
```
