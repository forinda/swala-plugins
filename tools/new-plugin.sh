#!/usr/bin/env bash
# Starts a plugin in the repo's layout, so every plugin looks the same:
#
#   tools/new-plugin.sh <id> [--name "Display Name"] [--grammar <git url> <tag or commit> [path]]
#                            [--server "<program> <args>" "<install hint>"] [--ext .x]... [--wasm]
#
# It writes plugins/<id>/plugin.json (version 0.1.0); with --grammar, the
# grammar pinned to the tag's commit, its queries in queries/ and its
# license as LICENSE-<repo>, then builds it and runs `swala --plugin check`
# when swala is on PATH. With --wasm, a code plugin: src/<id>.zig with a
# panel of its own, built to <id>.wasm. Fill in what it marks TODO.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
usage() { sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
[[ $# -ge 1 ]] || usage
id=$1; shift
[[ "$id" =~ ^[a-z0-9][a-z0-9-]{0,63}$ ]] || { echo "id: a-z, 0-9 and -, up to 64" >&2; exit 2; }
dir="$root/plugins/$id"
[[ -e "$dir" ]] && { echo "$dir: there already" >&2; exit 1; }
name=$id; repo=; ref=; sub=src; server=; hint=; exts=(); wasm=
while [[ $# -gt 0 ]]; do
  case $1 in
    --name) name=$2; shift 2 ;;
    --grammar) repo=$2; ref=$3; shift 3
      if [[ $# -gt 0 && $1 != --* ]]; then sub=$1; shift; fi ;;
    --server) server=$2; hint=$3; shift 3 ;;
    --ext) exts+=("$2"); shift 2 ;;
    --wasm) wasm=1; shift ;;
    *) usage ;;
  esac
done
[[ -z "$repo" || "$repo" == https://* ]] || { echo "--grammar: an https URL" >&2; exit 2; }

mkdir -p "$dir"
grammars='[]'
if [[ -n "$repo" ]]; then
  # The commit the tag (or commit) names: what CI builds and review reads.
  rev=$(git ls-remote "$repo" "refs/tags/$ref^{}" | cut -f1)
  [[ -n "$rev" ]] || rev=$(git ls-remote "$repo" "refs/tags/$ref" "refs/heads/$ref" | head -1 | cut -f1)
  [[ -n "$rev" ]] || rev=$ref
  [[ "$rev" =~ ^[0-9a-f]{40}$ ]] || { echo "--grammar: $ref names no commit in $repo" >&2; rm -rf "$dir"; exit 1; }
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  git init -q "$tmp"
  git -C "$tmp" fetch -q --depth 1 "$repo" "$rev"
  git -C "$tmp" checkout -q FETCH_HEAD
  base=$(basename "$repo" .git)
  mkdir -p "$dir/queries"
  qdir="$tmp/$(dirname "$sub")/queries"; [[ -d "$qdir" ]] || qdir="$tmp/queries"
  for q in highlights injections; do
    if [[ -f "$qdir/$q.scm" ]]; then
      { echo "; From $repo at $ref ($rev): queries/$q.scm."; cat "$qdir/$q.scm"; } > "$dir/queries/$q.scm"
    fi
  done
  [[ -f "$dir/queries/highlights.scm" ]] || echo "; TODO: highlights in swala's capture names (swala's README, Themes)." > "$dir/queries/highlights.scm"
  for l in LICENSE LICENSE.md LICENSE.txt COPYING; do
    [[ -f "$tmp/$l" ]] && { cp "$tmp/$l" "$dir/LICENSE-$base"; break; }
  done
  [[ -f "$dir/LICENSE-$base" ]] || echo "TODO: $repo's license" > "$dir/LICENSE-$base"
  # The grammar's name, and so its symbol: tree-sitter-toml's is toml.
  gname=${base#tree-sitter-}; gname=${gname//_/-}
  grammars=$(jq -n --arg n "$gname" --arg repo "$repo" --arg rev "$rev" --arg sub "$sub" \
    --argjson exts "$(printf '%s\n' "${exts[@]:-}" | jq -R 'select(length>0)' | jq -s .)" \
    --argjson inj "$([[ -f "$dir/queries/injections.scm" ]] && echo true || echo false)" '
    [ { name: $n, file_types: $exts, source: { repository: $repo, rev: $rev, path: $sub },
        highlights: "queries/highlights.scm" }
      + (if $inj then { injections: "queries/injections.scm" } else {} end)
      + { lexer: { line_comments: [], quotes: ["\""], numbers: true } } ]')
fi
servers='[]'
if [[ -n "$server" ]]; then
  read -r -a cmd <<<"$server"
  servers=$(jq -n --arg n "${cmd[0]##*/}" --arg lang "${gname:-$id}" --arg hint "$hint" \
    --argjson cmd "$(printf '%s\n' "${cmd[@]}" | jq -R . | jq -s .)" \
    --argjson exts "$(printf '%s\n' "${exts[@]:-}" | jq -R 'select(length>0)' | jq -s .)" '
    [ { name: ($n | ascii_downcase | gsub("[^a-z0-9-]"; "-")), language: $lang, file_types: $exts,
        command: $cmd, install_hint: $hint } ]')
fi
code='null'
if [[ -n "$wasm" ]]; then
  mkdir -p "$dir/src"
  cat > "$dir/src/$id.zig" <<ZIG
//! $name: a code plugin for swala (API 1, swala's README, "Code plugins").
//! Built to $id.wasm by tools/build-wasm.sh.

const swala = struct {
    extern "swala" fn panel_cols(panel: u32) u32;
    extern "swala" fn panel_rows(panel: u32) u32;
    extern "swala" fn panel_put(panel: u32, col: u32, row: u32, ptr: [*]const u8, len: u32, style: u32) void;
    extern "swala" fn panel_clear(panel: u32) void;
    extern "swala" fn timer(ms: u32) void;
};

export fn init(api: u32) i32 {
    if (api != 1) return 1;
    swala.timer(1000);
    return 0;
}

/// TODO: draw your panel; ask for the next tick with swala.timer.
export fn tick(now: i64) void {
    _ = now;
    swala.panel_clear(0);
    const text = "Hello from $name";
    swala.panel_put(0, 0, 0, text, text.len, 0);
    swala.timer(1000);
}
ZIG
  code=$(jq -n --arg m "$id.wasm" --arg id "$id" --arg t "$name" '{ module: $m, api: 1, panels: [ { id: $id, title: $t } ] }')
fi
jq -n --arg id "$id" --arg name "$name" --argjson g "$grammars" --argjson s "$servers" --argjson c "$code" '{
  schema: 1, id: $id, name: $name, version: "0.1.0",
  description: "TODO: one line, what it brings.",
  publisher: "swala-plugins", authors: ["TODO: Your Name <you@example.org>"], tags: [$id],
  license: "MIT", homepage: "https://github.com/forinda/swala-plugins", swala: ">=0.3.0",
  contributes: ({} + (if ($g|length) > 0 then { grammars: $g } else {} end)
                   + (if ($s|length) > 0 then { language_servers: $s } else {} end)
                   + (if $c then { wasm: $c } else {} end)) }' > "$dir/plugin.json"
echo "$dir: made; fill in its TODOs:"
grep -rn TODO "$dir" | sed "s|$root/||"
if [[ -n "$repo" || -n "$wasm" ]]; then
  "$root/tools/build-grammars.sh" "$dir" >/dev/null
  "$root/tools/build-wasm.sh" "$dir" >/dev/null
  if command -v swala >/dev/null; then swala --plugin check "$dir" || true; fi
fi
