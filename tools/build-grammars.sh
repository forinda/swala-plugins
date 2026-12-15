#!/usr/bin/env bash
# Builds each grammar of the plugins given (folders) from its pinned
# source, for every target swala-plugins ships: x86_64 and aarch64 Linux,
# glibc 2.31 and later. The libraries land in
# plugins/<id>/grammars/<name>/<arch>-linux.so, as swala looks for them.
# Needs git, jq and zig (0.17).
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
work="$root/.work"
targets=(x86_64 aarch64)
for dir in "$@"; do
  dir=$(cd "$dir" && pwd)
  jq -c '.contributes.grammars // [] | .[]' "$dir/plugin.json" | while read -r g; do
    name=$(jq -r .name <<<"$g")
    repo=$(jq -r '.source.repository // empty' <<<"$g")
    rev=$(jq -r '.source.rev // empty' <<<"$g")
    sub=$(jq -r '.source.path // "src"' <<<"$g")
    if [[ -z "$repo" || -z "$rev" ]]; then
      echo "$dir: grammar $name: no source to build from" >&2
      exit 1
    fi
    src="$work/$(basename "$dir")-$name"
    if [[ ! -d "$src/.git" ]] || [[ $(git -C "$src" rev-parse HEAD) != "$rev" ]]; then
      rm -rf "$src"
      git init -q "$src"
      git -C "$src" fetch -q --depth 1 "$repo" "$rev"
      git -C "$src" checkout -q FETCH_HEAD
    fi
    files=("$src/$sub/parser.c")
    [[ -f "$src/$sub/scanner.c" ]] && files+=("$src/$sub/scanner.c")
    mkdir -p "$dir/grammars/$name"
    for arch in "${targets[@]}"; do
      out="$dir/grammars/$name/$arch-linux.so"
      zig cc -target "$arch-linux-gnu.2.31" -shared -fPIC -O2 -std=c11 -I "$src/$sub" -o "$out" "${files[@]}"
      echo "$out"
    done
  done
done
