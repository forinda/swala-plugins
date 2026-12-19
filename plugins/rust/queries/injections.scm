; From tree-sitter/tree-sitter-rust v0.24.2 (77a3747266f4d621d0757825e6b11edcbf991ca5): queries/injections.scm.

((macro_invocation
  (token_tree) @injection.content)
 (#set! injection.language "rust")
 (#set! injection.include-children))

((macro_rule
  (token_tree) @injection.content)
 (#set! injection.language "rust")
 (#set! injection.include-children))
