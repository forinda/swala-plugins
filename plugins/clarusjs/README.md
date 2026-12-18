# clarusjs

[clarusjs](https://clarusjs.com) `.tscl` components in swala:

- **Coloring:** the template as HTML (tree-sitter-html), its `<script>` as TypeScript and its `<style>` as CSS. Install
  the `typescript` and `css` plugins for those two. `{{ }}` holes and `@if`/`@for` blocks are colored as text: there
  is no `.tscl` grammar yet.
- **Language server:** `clarusjs-ls`, the one the VS Code extension uses: diagnostics, completion, hover, go to
  definition and rename in templates. When it isn't on `PATH`, swala offers to download it the first time a `.tscl`
  file opens (`@clarusjs/language-server` 0.9.0 from npm, checked against its SHA-256) and runs it with Node.js: yours
  when it's recent enough, else swala's own, which swala offers to download too. Nothing is installed globally. To use
  your own copy instead, install it on `PATH`:

  ```sh
  npm install -g @clarusjs/language-server
  ```

## The project's own compiler

By default `clarusjs-ls` checks templates with the compiler it bundles. To use the project's own `clarusjs` (so the
editor agrees with your build), trust it in `config.json`. This runs code from the project's
`node_modules/clarusjs`, so set it only for projects you trust:

```json
{ "language_servers": { "tscl": { "command": ["clarusjs-ls", "--stdio"], "file_types": [".tscl"], "settings": { "trusted": true } } } }
```

This sets the whole server, so it runs the `clarusjs-ls` on your `PATH` rather than the plugin's download: install it
as above first.

See [Editor setup](https://clarusjs.com/guide/editor) in the clarusjs docs.
