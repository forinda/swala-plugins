#!/usr/bin/env bash
# Packages every plugin whose version has no release yet: grammars and code built,
# out/<id>@<version>.tar.gz, released as tag <id>@<version> (@ is in
# neither an id nor a version, so no two plugins share a tag); then
# index.json (all plugins' latest) uploaded to the rolling `index`
# release (an add-on server's languages and file types left out: swala
# suggests a plugin by them, and an add-on isn't what a file needs). A release's notes: the pull requests that changed the plugin
# since its last release (tools/notes.sh). Run by the release workflow on
# main, with the whole history. Needs gh, jq, git, zig.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
repo=${GITHUB_REPOSITORY:-forinda/swala-plugins}
mkdir -p out
entries=()
shopt -s nullglob
for dir in plugins/*/; do
  dir=${dir%/}; id=$(basename "$dir")
  m="$dir/plugin.json"; version=$(jq -r .version "$m"); tag="$id@$version"
  if ! [[ "$id" =~ ^[a-z0-9][a-z0-9-]{0,63}$ && "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && $(jq -r .id "$m") == "$id" ]]; then
    echo "$m: id or version isn't one (a-z0-9-; 1.2.3); not released" >&2
    exit 1
  fi
  archive="out/$tag.tar.gz"
  if gh release view "$tag" -R "$repo" >/dev/null 2>&1; then
    gh release download "$tag" -R "$repo" -p "$tag.tar.gz" -D out --clobber
    # The archive holds this plugin, at this version.
    [[ $(tar -xzOf "$archive" "$id/plugin.json" | jq -r '.id + "@" + .version') == "$tag" ]] || { echo "$tag: its archive isn't $tag" >&2; exit 1; }
  else
    tools/build-grammars.sh "$dir" >/dev/null
    tools/build-wasm.sh "$dir" >/dev/null
    tar -C plugins --sort=name --owner=0 --group=0 --numeric-owner --mtime='2026-01-01' -czf "$archive" "$id"
    tools/notes.sh "$id" "$tag" >out/notes.md
    # Tagged at the commit the archive was made from: the icon's URL below
    # reads the tag, so it must hold these bytes even if main moved since.
    gh release create "$tag" -R "$repo" --target "$(git rev-parse HEAD)" --title "$id $version" --notes-file out/notes.md "$archive"
  fi
  sha=$(sha256sum "$archive" | cut -d' ' -f1); size=$(stat -c %s "$archive")
  # Its icon as released (in the archive), fetched by swala from the tag.
  icon=null
  if name=$(jq -er '.icon // empty' "$m") && isha=$(tar -xzOf "$archive" "$id/$name" 2>/dev/null | sha256sum | cut -d' ' -f1) && tar -tzf "$archive" "$id/$name" >/dev/null 2>&1; then
    icon=$(jq -cn --arg url "https://raw.githubusercontent.com/$repo/$tag/plugins/$id/$name" --arg sha "$isha" '{url: $url, sha256: $sha}')
  fi
  entries+=("$(jq -c --arg url "https://github.com/$repo/releases/download/$tag/$tag.tar.gz" --arg sha "$sha" --argjson size "$size" --argjson icon "$icon" '{
    id, version, name, description, publisher, authors, tags, swala,
    kinds: (.contributes // {} | keys),
    languages: [.contributes.grammars // [] | .[] | .name] + [.contributes.language_servers // [] | .[] | select(.role != "add-on") | .language] | unique,
    file_types: [(.contributes.grammars // [] | .[] | .file_types // [] | .[]), (.contributes.language_servers // [] | .[] | select(.role != "add-on") | .file_types // [] | .[]), (.contributes.file_types // {} | keys[])] | unique,
    files: [.contributes.grammars // [] | .[] | .files // [] | .[]] | unique,
    url: $url, sha256: $sha, size: $size } + (if $icon then {icon: $icon} else {} end)' "$m")")
done
{ [[ ${#entries[@]} -gt 0 ]] && printf '%s\n' "${entries[@]}"; true; } | jq -s '{ schema: 1, plugins: . }' > out/index.json
gh release view index -R "$repo" >/dev/null 2>&1 || gh release create index -R "$repo" --title "Plugin index" --notes "index.json: every plugin's latest version." --latest=false
gh release upload index -R "$repo" out/index.json --clobber
