#!/usr/bin/env bash
# Builds the code of each plugin given (folders): src/<name>.zig into the
# module its plugin.json names (contributes.wasm.module, <name>.wasm, at
# the plugin's top), for swala's WebAssembly runtime. Never committed, as
# grammars aren't. Needs jq and zig (0.17, as CI pins).
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$root/.work"
for dir in "$@"; do
  dir=$(cd "$dir" && pwd)
  module=$(jq -r '.contributes.wasm.module // empty' "$dir/plugin.json")
  [[ -n "$module" ]] || continue
  # Untrusted (a pull request's): a plain name at the plugin's top.
  [[ "$module" =~ ^[a-z0-9][a-z0-9-]{0,63}\.wasm$ ]] || { echo "$dir: module $module: a name like pet.wasm" >&2; exit 1; }
  src="$dir/src/${module%.wasm}.zig"
  [[ -f "$src" ]] || { echo "$dir: $module: no src/${module%.wasm}.zig to build it from" >&2; exit 1; }
  (cd "$dir/src" && zig build-exe "$(basename "$src")" -target wasm32-freestanding -O ReleaseSmall -fno-entry -rdynamic \
    --cache-dir "$root/.work/zig-cache" -femit-bin="$dir/$module")
  echo "$dir/$module"
done
