#!/usr/bin/env bash
# Builds each grammar of the plugins given (folders) from its pinned
# source, for every target swala-plugins ships: x86_64 and aarch64 Linux,
# glibc 2.31 and later. The libraries land in
# plugins/<id>/grammars/<name>/<arch>-linux.so, as swala looks for them.
# Needs git, jq, zig (0.17) and GNU coreutils (timeout, stat).
set -euo pipefail
# Only https, whatever a repository URL says (no ext::, no file://).
export GIT_ALLOW_PROTOCOL=https
root=$(cd "$(dirname "$0")/.." && pwd)
work="$root/.work"
targets=(x86_64 aarch64)
# Seconds a grammar's library may take to build, per target.
budget=${GRAMMAR_BUILD_BUDGET:-300}
# timeout 0 would mean no deadline: a positive whole number only.
[[ "$budget" =~ ^[1-9][0-9]*$ ]] || { echo "GRAMMAR_BUILD_BUDGET: $budget isn't a positive whole number of seconds" >&2; exit 1; }
for dir in "$@"; do
  dir=$(cd "$dir" && pwd)
  # Lexer rules alone (no highlights) have nothing to build.
  jq -c '.contributes.grammars // [] | .[] | select(.highlights)' "$dir/plugin.json" | while read -r g; do
    name=$(jq -r .name <<<"$g")
    repo=$(jq -r '.source.repository // empty' <<<"$g")
    rev=$(jq -r '.source.rev // empty' <<<"$g")
    sub=$(jq -r '.source.path // "src"' <<<"$g")
    # Untrusted (a pull request's): checked before git or a path sees them.
    if ! [[ "$name" =~ ^[a-z0-9][a-z0-9-]{0,63}$ && "$repo" =~ ^https://[A-Za-z0-9._~/-]+$ && "$rev" =~ ^[0-9a-f]{40}$ ]] \
      || [[ "$sub" == /* || "/$sub/" == */../* || ! "$sub" =~ ^[A-Za-z0-9._/-]+$ ]]; then
      echo "$dir: grammar $name: its name or source isn't one (https URL, 40-hex commit, a path inside)" >&2
      exit 1
    fi
    src="$work/$(basename "$dir")-$name"
    if [[ ! -d "$src/.git" ]] || [[ $(git -C "$src" rev-parse HEAD) != "$rev" ]]; then
      rm -rf "$src"
      git init -q "$src"
      git -C "$src" fetch -q --depth 1 -- "$repo" "$rev"
      git -C "$src" checkout -q FETCH_HEAD
    fi
    files=("$src/$sub/parser.c")
    [[ -f "$src/$sub/scanner.c" ]] && files+=("$src/$sub/scanner.c")
    mkdir -p "$dir/grammars/$name"
    for arch in "${targets[@]}"; do
      out="$dir/grammars/$name/$arch-linux.so"
      # A budget per build (swala#318): the largest grammars (SQL's 45 MB
      # parser.c) build in under 10 s; one past it is refused.
      start=$SECONDS
      if ! timeout "$budget" zig cc -target "$arch-linux-gnu.2.31" -shared -fPIC -O2 -std=c11 -I "$src/$sub" -o "$out" "${files[@]}"; then
        echo "$dir: grammar $name for $arch: not built within ${budget}s, or failed" >&2
        exit 1
      fi
      echo "$out: $(( $(stat -c %s "$out") / 1024 )) KiB in $(( SECONDS - start ))s" >&2
      echo "$out"
    done
  done
done
