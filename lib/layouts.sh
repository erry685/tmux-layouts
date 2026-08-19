# shellcheck shell=bash
# helpers for reading flat JSON layout files with plain shell tools

layout_dir() {
  printf '%s\n' "${TMUX_LAYOUTS_DIR:-$HOME/.config/tmux-layouts}"
}

valid_layout_name() {
  case "$1" in
    ""|*[!a-z0-9-]*) return 1 ;;
    -*|*-) return 1 ;;
  esac
  return 0
}

layout_path() {
  name=$1
  dir=$(layout_dir)
  for candidate in "$dir/$name.json" "$dir/$name"; do
    if [ -f "$candidate" ]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

list_layouts() {
  dir=$(layout_dir)
  [ -d "$dir" ] || return 0
  for f in "$dir"/*.json; do
    [ -f "$f" ] || continue
    base=${f##*/}
    printf '%s\n' "${base%.json}"
  done
}

layout_field() {
  file=$1
  key=$2
  [ -f "$file" ] || return 1
  sed -n 's/.*"'"$key"'"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$file" | head -n 1
}

expand_home() {
  case "$1" in
    "~") printf '%s\n' "$HOME" ;;
    "~/"*) printf '%s/%s\n' "$HOME" "${1#\~/}" ;;
    *) printf '%s\n' "$1" ;;
  esac
}
