#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."

pass=0
fail=0

ok() {
  printf 'ok %s\n' "$1"
  pass=$((pass + 1))
}

bad() {
  printf 'not ok %s\n' "$1"
  fail=$((fail + 1))
}

for script in bin/tmux-up lib/layouts.sh tests/run-tests.sh; do
  if bash -n "$script" 2>/dev/null; then
    ok "syntax $script"
  else
    bad "syntax $script"
  fi
done

if command -v python3 >/dev/null 2>&1; then
  for f in layouts/*.json; do
    if python3 -m json.tool "$f" >/dev/null 2>&1; then
      ok "json $f"
    else
      bad "json $f"
    fi
  done
fi

TMUX_LAYOUTS_DIR=layouts
export TMUX_LAYOUTS_DIR
# shellcheck source=../lib/layouts.sh
. lib/layouts.sh

if valid_layout_name standard; then
  ok "accept plain name"
else
  bad "accept plain name"
fi

if valid_layout_name "Bad Name"; then
  bad "reject spaced name"
else
  ok "reject spaced name"
fi

out=$(./bin/tmux-up standard --dry-run)

case $out in
  *"new-session -d -s work"*) ok "dry run session" ;;
  *) bad "dry run session" ;;
esac

case $out in
  *"new-window -t work -n editor"*) ok "dry run first window" ;;
  *) bad "dry run first window" ;;
esac

case $out in
  *"new-window -t work -n logs"*) ok "dry run last window" ;;
  *) bad "dry run last window" ;;
esac

review=$(./bin/tmux-up review --dry-run)

case $review in
  *"new-session -d -s review -n diff"*) ok "review layout session" ;;
  *) bad "review layout session" ;;
esac

if ./bin/tmux-up nope >/dev/null 2>&1; then
  bad "missing layout exits non-zero"
else
  ok "missing layout exits non-zero"
fi

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
