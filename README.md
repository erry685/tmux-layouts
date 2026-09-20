# tmux-layouts

Versioned tmux layouts for people who rebuild the same session every morning. Each layout is a small JSON file; `bin/tmux-up` reads it and either attaches to the matching session or builds it window by window.

```
$ git clone https://github.com/erry685/tmux-layouts
$ cd tmux-layouts
$ ./bin/tmux-up --list
review
standard

$ ./bin/tmux-up standard --dry-run
tmux new-session -d -s work -n editor -c /home/you/src
tmux new-window -t work -n shell -c /home/you/src
tmux new-window -t work -n logs -c /home/you/src
```

Drop `--dry-run` to create the session and attach to it.

## How it works

`bin/tmux-up` is a thin wrapper around three or four tmux calls. It sources `lib/layouts.sh`, resolves a layout file from `$TMUX_LAYOUTS_DIR` (default `~/.config/tmux-layouts`), and reads four flat fields: `session`, `root`, `windows`, and `name`. The `windows` field is a comma-separated string so the whole file stays readable with `sed` and no JSON library.

If the named session already exists, the script attaches instead of rebuilding it. If `tmux` is missing, it prints the plan, which keeps the script useful on machines where sessions are provisioned later.

## Layout files

A layout is a flat object:

```json
{
  "name": "standard",
  "session": "work",
  "root": "~/src",
  "windows": "editor,shell,logs"
}
```

- `name` matches the file stem and uses lowercase letters, digits, and dashes only.
- `root` is the working directory for every window; a leading `~` expands to `$HOME`.
- `windows` is ordered, and the first entry becomes the initial window.

## Options

| flag | effect |
| --- | --- |
| `--list` | print layout names found in the layout directory |
| `--dry-run` | print tmux commands without executing them |
| `--root DIR` | override the layout root |
| `--session NAME` | override the session name |
| `TMUX_LAYOUTS_DIR` | directory scanned for `*.json` layouts |

Exit codes: `0` success, `2` bad usage or invalid layout name, `3` layout not found, `4` malformed layout.

## Development and tests

```
$ ./tests/run-tests.sh
```

The suite checks `bash -n` on every script, parses each layout with `python3 -m json.tool` when Python is present, and asserts the dry-run output for the `standard` layout. No network access and nothing beyond the base system.

## Limitations

Layouts are flat on purpose: no nested panes, no per-window commands, no hooks. Sourcing arbitrary shell from a layout file would be convenient and is exactly what this tool avoids. MIT licensed; see `LICENSE`.
