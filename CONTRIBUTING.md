# Contributing a plugin

One plugin per pull request, in `plugins/<id>/`, the folder named for its id (`a-z`, `0-9`, `-`). Start it with
the template, so it has the layout CI takes:

```sh
tools/new-plugin.sh toml --name TOML \
  --grammar https://github.com/tree-sitter-grammars/tree-sitter-toml v0.7.0 \
  --server "taplo lsp stdio" "cargo install taplo-cli --features lsp" \
  --ext .toml
```

It pins the tag to its commit, copies the grammar's queries and license, writes `plugin.json`, builds the grammar
and runs `swala --plugin check`. Fill in what it marks `TODO`; CI refuses a plugin with a `TODO` left.

A language with no tree-sitter grammar worth its size (`.env`) can be colored by `lexer` rules alone: a grammar
entry with no `highlights` and no `source` (swala's README, Plugins). Nothing is built for it.

A plugin holds only:

```
plugin.json
README.md                     optional
LICENSE-<what>                each license of what it carries
queries/*.scm                 a grammar's queries (queries/<grammar>/*.scm with several grammars)
src/*.zig                     a code plugin's source (src/<name>.zig, built to <name>.wasm)
themes/*.json                 a theme's light and dark files
icon.svg                      its icon (ICONS.md)
icons/*.json                  an icon set (Iconify JSON, at most 8 MiB)
icons/*.svg                   icons as files
```

## The manifest

`plugin.json` as swala's README ("Plugins") describes it, and here also:

- `authors` (one at least) and `tags` (one at least).
- `version`, raised on every change: CI compares it with `main`'s.
- Each grammar's `source`, where CI builds it from:
  `{ "repository": "https://github.com/…", "rev": "<a commit's 40-character SHA>", "path": "src" }`. A tag or a
  branch isn't taken: the commit is what's reviewed.

## Icon

Give the plugin an `icon.svg` and `"icon": "icon.svg"` in its manifest: a language's logo from
[Simple Icons](https://simpleicons.org) when its project's terms allow it, else something drawn for it (themes: a
swatch of their palette). Paths and shapes only (no text, masks, clip paths, filters, gradients or images), at most
64 KiB. Say where it comes from in [ICONS.md](ICONS.md). The index points at it as released, with its sha256.

## Grammars

- Its queries live in the plugin (`queries/highlights.scm`, `queries/injections.scm`), copied from the grammar's
  repository at that commit, or written for swala; say which at the top of each file. A query in swala's capture
  names (`keyword`, `string`, `function`…: swala's README, "Themes") colors best.
- The grammar's license goes in the plugin, as `LICENSE-<grammar>`.
- Libraries are built by `tools/build-grammars.sh` for `x86_64-linux` and `aarch64-linux` (glibc 2.31 and later),
  with `zig cc` (and GNU coreutils' `timeout` and `stat`), each within 300 seconds (`GRAMMAR_BUILD_BUDGET`), its size and time printed. swala refuses a
  library over 32 MiB and a plugin over 128 MiB unpacked or 4096 files (`swala --plugin check`, from swala 0.5);
  the largest grammars fit well (SQL's library 13.6 MB, built in 9 s). A grammar whose generated `parser.c` isn't
  on its main branch can pin it elsewhere: SQL's is on `gh-pages`. Build and check one locally:

  ```sh
  tools/build-grammars.sh plugins/<id>
  swala --plugin check plugins/<id>
  ```

## Code plugins

A plugin that runs code (a pet, a game, a clock) is Zig built to WebAssembly, run by swala's own sandbox: it can draw
in its panels and nothing else (swala's README, "Code plugins"). Start one with `tools/new-plugin.sh <id> --wasm`:
`src/<id>.zig` and `contributes.wasm` in its manifest. `tools/build-wasm.sh` builds it (`wasm32-freestanding`,
`ReleaseSmall`) into the module the manifest names; the `.wasm` is never committed, CI builds it. Build and check
one locally:

```sh
tools/build-wasm.sh plugins/<id>
swala --plugin check plugins/<id>
```

## Themes

A theme plugin's id ends in `-theme` (`catppuccin-theme`), so it never takes the name a language or another
kind of plugin for the same project would want (a `vscode` or `github` plugin of another kind later). A theme is a pair, `contributes.themes`: `{ "name", "title", "light": "themes/<l>.json", "dark": "themes/<d>.json" }`,
both files in the plugin (swala's README, "Themes", says what a theme file holds). Several pairs may share a light or
a dark file. Each file:

- inherits `dark` or `light` (or another file in the plugin) and sets every `ui` color and every role in `syntax`
  (`keyword`, `function`, `type`, `variable`, `constant`, `string`, `number`, `comment`, `operator`, `punctuation`,
  `property`, `tag`, `attribute`, `namespace`, `macro`, `escape`, `label`, `error`, `heading`, `emphasis`, `strong`,
  `link`, `literal`), so nothing comes from the preset by accident; dotted names (`variable.parameter`) where the
  theme tells them apart;
- has a `title` and an `author`;
- passes zui's contrast pairs ([theme-pairs.json](https://github.com/forinda/z-ui/blob/main/docs/theme-pairs.json):
  4.5:1 for text and code, 3:1 for borders, scrollbars, the caret, warnings). What was changed from upstream for that
  goes in the plugin's README.

A port of a VS Code theme can start from `tools/import-vscode-theme.py`, which maps a VS Code theme's workbench and token
colors (TextMate scopes, then semantic tokens) onto swala's, raises what falls short of the pairs and prints each
change:

```sh
curl -fsSLO https://raw.githubusercontent.com/forinda/z-ui/main/docs/theme-pairs.json
python3 tools/import-vscode-theme.py theme-pairs.json <vscode-theme.json> plugins/<id>/themes/<name>.json "<Title>" "<Author>"
swala --plugin check plugins/<id>
```

Look at the result in swala, light and dark, before sending it. The upstream's license goes in the plugin as
`LICENSE-<upstream>`.

## Language servers

Name a program on `PATH` with an `install_hint`, or a `download` per platform: its URL, sha256 and size. CI fetches
every download, and every package `with` it, and compares its sha256 and size. Never commit a server's binary.

A server published on npm runs on swala's own Node.js (`"runtime": "node"`, swala >=0.6.0), never asking for a global
`npm install`: its tarball as the `download` (`"format": "tar.gz"`), with `"unpack": "all"` and `program` inside the
package when its script needs the files beside it (pyright's `langserver.index.js`), and other npm packages it needs
in `with` (typescript-language-server's `typescript`, found through `${download:typescript}` in its `settings`). Keep an
`install_hint` for systems swala has no Node.js for. The [typescript](plugins/typescript/plugin.json) and
[python](plugins/python/plugin.json) plugins are the examples.

## Review

CI runs `swala --plugin check` (swala at `SWALA_REF`) on every changed plugin, after building its grammars; checks
the version was raised; and fetches downloads. A maintainer reviews the rest: the grammar's source and commit, the
queries, the licenses. A grammar is native code that runs inside swala, so its source is read before it's taken. `swala --plugin check`
loads it too, running its code: run it on plugins you'd install, and CI runs it with a read-only token and no
secrets.

On merge to `main`, `tools/package.sh` releases each new version as `<id>@<version>.tar.gz` (tag `<id>@<version>`)
and updates `index.json` in the `index` release. A release's notes are the pull requests that changed the plugin since its last
release, by title (`tools/notes.sh <id> <tag>` prints them): write titles for the plugin's users. A batch (a pull
request from a `batch-*` branch) is read as the pull requests and commits it holds.
