#!/usr/bin/env bash
# Checks the plugins changed since $BASE (a git ref, default origin/main):
# `swala --plugin check` on each (built grammars and code first), its version
# raised over the base's, and every language server download fetched and
# its sha256 and size compared (and those of the packages `with` it). Needs swala on PATH (SWALA_REF's), git, jq, curl.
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
      plugin.json|README.md|LICENSE*|icon.svg|queries/*.scm|queries/*/*.scm|themes/*.json|icons/*.json|icons/*.svg|src/*.zig) ;;
      *) echo "$dir/$f: not part of a plugin's layout (CONTRIBUTING.md)" >&2; status=1 ;;
    esac
  done < <(git ls-files -- "$dir" | sed "s|^$dir/||")
  # Its icon (swala reads at most 64 KiB), named in plugin.json when there.
  if [[ -f "$dir/icon.svg" ]]; then
    (( $(wc -c <"$dir/icon.svg") <= 65536 )) || { echo "$dir/icon.svg: over 64 KiB" >&2; status=1; }
    [[ $(jq -r '.icon // ""' "$dir/plugin.json") == "icon.svg" ]] || { echo "$dir/plugin.json: \"icon\": \"icon.svg\" missing" >&2; status=1; }
  fi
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
  # Each download and the packages `with` it, once per url: sha256 and size.
  # Every entry naming a url must say the same of it, or one would go unchecked.
  while read -r url; do
    echo "$dir/plugin.json: $url: entries disagree on its sha256 or size" >&2; status=1
  done < <(jq -r '[.contributes.language_servers // [] | .[] | .download // {} | .[] | ., (.with // [] | .[]) | {url, sha256, size}] | group_by(.url) | .[] | select((map({sha256, size}) | unique | length) > 1) | .[0].url' "$dir/plugin.json")
  while read -r d; do
    url=$(jq -r .url <<<"$d"); want=$(jq -r .sha256 <<<"$d"); size=$(jq -r '.size // empty' <<<"$d")
    file=$(mktemp)
    if ! curl -fsSL "$url" -o "$file"; then echo "$dir: $url: can't fetch" >&2; status=1; rm -f "$file"; continue; fi
    got=$(sha256sum "$file" | cut -d' ' -f1); bytes=$(wc -c <"$file"); rm -f "$file"
    [[ "$got" == "$want" ]] || { echo "$dir: $url: sha256 $got, not $want" >&2; status=1; }
    [[ -z "$size" || "$bytes" == "$size" ]] || { echo "$dir: $url: $bytes bytes, not $size" >&2; status=1; }
  done < <(jq -c '[.contributes.language_servers // [] | .[] | .download // {} | .[] | ., (.with // [] | .[]) | {url, sha256, size}] | unique_by(.url) | .[]' "$dir/plugin.json")
done
exit $status
