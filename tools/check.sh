#!/usr/bin/env bash
# Checks the plugins changed since $BASE (a git ref, default origin/main):
# `swala --plugin check` on each (built grammars and code first), its version
# raised over the base's, and every language server download fetched and
# its sha256 compared. Needs swala on PATH (SWALA_REF's), git, jq, curl.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
base=${BASE:-origin/main}
cd "$root"
mapfile -t changed < <(git diff --name-only "$base"...HEAD -- plugins | cut -d/ -f2 | sort -u)
status=0
for id in "${changed[@]}"; do
  dir="plugins/$id"
  [[ -d "$dir" ]] || { echo "$id: removed"; continue; }
  # The layout tools/new-plugin.sh makes, and nothing else.
  while read -r f; do
    case $f in
      plugin.json|README.md|LICENSE*|queries/*.scm|queries/*/*.scm|themes/*.json|icons/*.svg|src/*.zig) ;;
      *) echo "$dir/$f: not part of a plugin's layout (CONTRIBUTING.md)" >&2; status=1 ;;
    esac
  done < <(git ls-files -- "$dir" | sed "s|^$dir/||")
  grep -rn "TODO" "$dir" --include=plugin.json --include='*.scm' --include='*.zig' >&2 && { echo "$dir: TODOs left" >&2; status=1; }
  tools/build-grammars.sh "$dir" >/dev/null
  tools/build-wasm.sh "$dir" >/dev/null
  swala --plugin check "$dir" || status=1
  new=$(jq -r .version "$dir/plugin.json")
  [[ "$new" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "$dir/plugin.json: version $new: 1.2.3 only" >&2; status=1; }
  if old=$(git show "$base:$dir/plugin.json" 2>/dev/null | jq -r .version); then
    if [[ "$old" == "$new" || $(printf '%s\n%s\n' "$old" "$new" | sort -V | tail -1) != "$new" ]]; then
      echo "$dir/plugin.json: version $new: raise it over $old" >&2
      status=1
    fi
  fi
  while read -r d; do
    url=$(jq -r .url <<<"$d"); want=$(jq -r .sha256 <<<"$d")
    got=$(curl -fsSL "$url" | sha256sum | cut -d' ' -f1) || { echo "$dir: $url: can't fetch" >&2; status=1; continue; }
    [[ "$got" == "$want" ]] || { echo "$dir: $url: sha256 $got, not $want" >&2; status=1; }
  done < <(jq -c '.contributes.language_servers // [] | .[] | .download // {} | .[]' "$dir/plugin.json")
done
exit $status
