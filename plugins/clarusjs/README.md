# clarusjs

[clarusjs](https://clarusjs.com) `.tscl` components in swala:

- **Coloring:** the template as HTML (tree-sitter-html), its `<script>` as TypeScript and its `<style>` as CSS. Install
  the `typescript` and `css` plugins for those two. `{{ }}` holes and `@if`/`@for` blocks are colored as text: there
  is no `.tscl` grammar yet.
- **Language server:** `clarusjs-ls`, the one the VS Code extension uses: diagnostics, completion, hover, go to
  definition and rename in templates. Install it with:

  ```sh
  npm i -g @clarusjs/language-server
  ```

## The project's own compiler

By default `clarusjs-ls` checks templates with the compiler it bundles. To use the project's own `clarusjs` (so the
editor agrees with your build), trust it in `config.json`. This runs code from the project's
`node_modules/clarusjs`, so set it only for projects you trust:

```json
{ "language_servers": { "tscl": { "command": ["clarusjs-ls", "--stdio"], "file_types": [".tscl"], "settings": { "trusted": true } } } }
```

See [Editor setup](https://clarusjs.com/guide/editor) in the clarusjs docs.
