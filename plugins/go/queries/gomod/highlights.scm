; From camdencheek/tree-sitter-go-mod v1.1.0 at 3b01edce2b9ea6766ca19328d1850e456fde3103: queries/highlights.scm.

[
  "require"
  "replace"
  "go"
  "toolchain"
  "exclude"
  "retract"
  "module"
] @keyword

"=>" @operator

(comment) @comment

[
(version)
(go_version)
] @string
