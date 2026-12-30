# swala-plugins

Plugins for [swala](https://github.com/forinda/swala): languages (grammars and language servers), code plugins
that run in swala's WebAssembly sandbox (Pets: an ASCII cat), color themes, and later icon sets, formatters and linters. swala itself comes with JSON and Markdown (and Zig's colors, without a language server); everything else is a plugin
here, so swala stays small and you add only what you use.

## Installing

From swala 0.4.0, install a plugin by its id with swala's CLI (or from Settings, `Ctrl+,` › **Plugins**). swala reads
the [index](#the-index), downloads the plugin's archive, checks its sha256 and unpacks it into
`~/.local/share/swala/plugins/<id>/`:

```sh
swala --plugin install python   # install the latest version the index has
swala --plugin list             # the plugins installed, their versions, and whether they're on
swala --plugin update python    # move to the index's newer version, if there is one
swala --plugin remove python    # remove it
swala --plugin check plugins/python  # check a plugin folder as swala reads it (for authors)
```

### By hand

With a swala before 0.4.0, unpack a plugin's archive from
[Releases](https://github.com/forinda/swala-plugins/releases) into `~/.local/share/swala/plugins/` and start swala
again:

```sh
mkdir -p ~/.local/share/swala/plugins
curl -fsSL https://github.com/forinda/swala-plugins/releases/download/python@1.0.0/python@1.0.0.tar.gz \
  | tar -xz -C ~/.local/share/swala/plugins
```

## The index

Every plugin's latest version, with its archive's URL and sha256, is in
[`index.json`](https://github.com/forinda/swala-plugins/releases/download/index/index.json):

```json
{ "schema": 1, "plugins": [ { "id": "python", "version": "1.0.0", "name": "Python", "description": "…",
  "publisher": "…", "authors": ["…"], "tags": ["…"], "kinds": ["grammars", "language_servers"], "swala": ">=0.3.0",
  "languages": ["python"], "file_types": [".py", ".pyi"], "files": [],
  "url": "https://…/python@1.0.0.tar.gz", "sha256": "…", "size": 123456 } ] }
```

## Languages

Each colors its files with a tree-sitter grammar (or lexer rules) and names a language server swala starts for them; a
server not installed is said in swala with how to get it.

| Plugin | Languages | Files | Language server |
|---|---|---|---|
| `bash` | Shell | `.sh`, `.bash`, `.zsh`, `.ksh` | bash-language-server |
| `c-cpp` | C, C++ | `.c`; `.cpp`, `.cc`, `.cxx`, `.c++`, `.h`, `.hpp`, `.hh`, `.hxx`, `.h++`, `.ipp`, `.tpp`, `.inl` (`.h` as C++) | clangd (`compile_commands.json` in the folder or `build/`) |
| `csharp` | C# | `.cs`, `.csx` | csharp-ls (needs the .NET SDK) |
| `css` | CSS | `.css` | vscode-css-language-server |
| `dotenv` | .env | `.env` | none |
| `go` | Go, go.mod, go.work | `.go`, `go.mod`, `go.work` | gopls |
| `html` | HTML | `.html`, `.htm`, `.xhtml` | vscode-html-language-server |
| `java-kotlin` | Java, Kotlin | `.java`; `.kt`, `.kts` | jdtls (downloaded, on swala's own Java), kotlin-lsp (downloaded, with its own Java) |
| `emmet` | HTML, CSS, SCSS, Less, SVG, XML | (adds to their own) | emmet-language-server, an add-on beside their main server |
| `javascript` | JavaScript | `.js`, `.mjs`, `.cjs`, `.jsx` | none (the `typescript` plugin's) |
| `json` | JSON, JSONC | `.json`, `.jsonc` (colored by swala itself) | vscode-json-language-server, with schemas for swala's own files |
| `markdown` | Markdown | `.md`, `.markdown` (colored by swala itself) | marksman |
| `php` | PHP | `.php`, `.phtml`, `.php8`, `.phps` (the HTML around it too) | Phpactor (downloaded when it isn't installed; needs PHP) |
| `python` | Python | `.py`, `.pyi`, `.pyw` | pyright |
| `ruby` | Ruby | `.rb`, `.rake`, `.gemspec`, `.ru`, `.rbw`, `Gemfile`, `Rakefile`, `Vagrantfile`… | ruby-lsp |
| `rust` | Rust | `.rs` | rust-analyzer (downloaded when it isn't installed) |
| `sql` | SQL | `.sql`, `.psql`, `.pgsql`, `.mysql` | sqls (downloaded when it isn't installed, x86_64) |
| `typescript` | TypeScript, TSX, JavaScript, JSX | `.ts`, `.mts`, `.cts`, `.tsx`; `.js`, `.mjs`, `.cjs`, `.jsx` | typescript-language-server (downloaded, with TypeScript), or TypeScript 7 (Select TypeScript Version) |
| `yaml-toml` | YAML, TOML | `.yaml`, `.yml`; `.toml`, `Cargo.lock`, `uv.lock`, `poetry.lock`, `Pipfile` | Taplo for TOML (downloaded when it isn't installed) |

## Composers

Agents in swala's Composer (the Agent Client Protocol).

| Plugin | Agent |
|---|---|
| `claude` | Claude, through `claude-agent-acp` (off until you turn it on in Plugins) |

## Themes

Each a light and a dark variant, following the desktop's color scheme; pick one in swala's settings window (Ctrl+Comma,
Theme) or with `"theme": "<plugin>:<name>"` (`"github-theme:dimmed"`) in config.json.

| Plugin | Themes (`<plugin>:<name>`) |
|---|---|
| `catppuccin-theme` | `mocha`, `macchiato`, `frappe` (each with Latte for light) |
| `rose-pine-theme` | `main`, `moon` (each with Dawn for light) |
| `gruvbox-theme` | `medium`, `hard`, `soft` |
| `github-theme` | `default`, `dimmed`, `high-contrast`, `colorblind`, `classic` |
| `vscode-theme` | `plus` (Light+ / Dark+), `classic` (Visual Studio), `high-contrast` |
| `solarized-theme` | `solarized` |

## Icon sets

`vivid-icons` (swala 0.6.1 and later) gives files and folders their icons in the explorer, tabs and lists: 1,150 icons,
tinted to a look of their own. Files are matched by type (1,342), whole name (1,941), language (194) and path rules
(`.config/eslintrc`, `.github/workflows/`), folders by name in Material's forms (`src`, `.github`, `__tests__`; 4,096)
with an open icon each, and some icons have a light-theme variant.

The icons and their mappings are the work of [Material Icon Theme for VS
Code](https://github.com/material-extensions/vscode-material-icon-theme) by Material Extensions (MIT), one of VS Code's
most loved extensions. Thank you: without it, swala's explorer would be a lot greyer. `.tscl` files have their own project's icon (`tools/vivid-extras/`). Pick it
in the settings window (Appearance › File icons) or with `"icon_set": "vivid-icons:vivid"`.

`python3 tools/vivid-icons.py <material-icon-theme checkout>` makes the set again (plain Python 3): it reads Material's mappings,
tints each icon, draws gradients as one color and leaves out clip paths, so every icon is one swala can draw.

## Layout

```
plugins/<id>/plugin.json      the manifest (swala's README, "Plugins", says what's in it)
plugins/<id>/icon.svg         its icon (ICONS.md), named by plugin.json's "icon"
plugins/<id>/queries/*.scm    a grammar's queries
plugins/<id>/LICENSE*         the licenses of what the plugin carries
plugins/<id>/src/*.zig        a code plugin's source, built to <name>.wasm
plugins/<id>/themes/*.json    a theme plugin's light and dark files
plugins/<id>/icons/*.json     an icon set (Iconify JSON)
SWALA_REF                     the swala commit CI checks plugins with
tools/new-plugin.sh           starts a plugin in this layout (CONTRIBUTING.md)
ICONS.md                      where each plugin's icon.svg comes from, and its terms
tools/                        build, check and package scripts
```

Grammar libraries are built by CI from each grammar's pinned `source`, and code plugins' modules from their `src/`
(`tools/build-wasm.sh`); neither is committed. Language servers are
never committed either: a plugin names a program on `PATH`, or a download by URL and sha256.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

The repository is MIT licensed; each plugin states its own license and carries those of what it ships (a grammar's,
its queries').
