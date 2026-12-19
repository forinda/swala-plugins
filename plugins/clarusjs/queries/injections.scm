; Written for swala's clarusjs plugin, from tree-sitter/tree-sitter-html v0.23.2's queries/injections.scm: a .tscl
; component's <script> is TypeScript (<script lang="ts">, and plain JavaScript parses as TypeScript too).

((script_element
  (raw_text) @injection.content)
 (#set! injection.language "typescript"))

((style_element
  (raw_text) @injection.content)
 (#set! injection.language "css"))
