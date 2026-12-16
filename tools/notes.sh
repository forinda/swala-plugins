#!/usr/bin/env bash
# Release notes for one plugin: tools/notes.sh <id> <tag>. A line per pull
# request merged since the plugin's previous release (its latest
# <id>@<version> tag other than <tag>) that changed plugins/<id>/: its
# title and number. A batch (a pull request from a batch-* branch) is
# read as what it holds: the pull requests merged inside it and the
# commits on it that came through none of them, each by its subject.
# Nothing found: "<id> <version>". Needs the history (a full clone).
set -euo pipefail
id=$1 tag=$2
cd "$(dirname "$0")/.."
prev=$(git tag -l "$id@*" --sort=-v:refname | grep -vxF "$tag" | head -n 1 || true)
lines=()
# What commit $1 itself changed in the plugin's folder (a merge: what it
# brought over its first parent).
touches() {
  local base
  base=$(git rev-parse -q --verify "$1^1") || base=$(git hash-object -t tree /dev/null)
  ! git diff --quiet "$base" "$1" -- "plugins/$id/"
}
entry() {
  local subject body
  subject=$(git log -1 --format=%s "$1")
  body=$(git log -1 --format=%b "$1" | head -n 1)
  if [[ $subject =~ ^Merge\ pull\ request\ \#([0-9]+)\  ]]; then
    lines+=("- ${body:-$subject} (#${BASH_REMATCH[1]})")
  else
    lines+=("- $subject")
  fi
}
while read -r c; do
  if ! git rev-parse -q --verify "$c^2" >/dev/null; then
    touches "$c" && entry "$c"
    continue
  fi
  inner=$(git rev-list --topo-order --merges --grep='^Merge pull request #' "$c^2" "^$c^1")
  if [[ $(git log -1 --format=%s "$c") =~ ^Merge\ pull\ request\ \#[0-9]+\ from\ [^\ ]+/batch- ]]; then
    for k in $inner $(git rev-list --topo-order --no-merges "$c^2" "^$c^1" $(for k in $inner; do echo "^$k^2"; done)); do
      touches "$k" && entry "$k"
    done
  else
    touches "$c" && entry "$c"
    for k in $inner; do touches "$k" && entry "$k"; done
  fi
done < <(git rev-list --first-parent "${prev:+$prev..}HEAD")
if [[ ${#lines[@]} -eq 0 ]]; then
  echo "$id ${tag#*@}"
else
  printf '%s\n' "${lines[@]}"
fi
