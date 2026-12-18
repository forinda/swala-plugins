; From tree-sitter/tree-sitter-cpp v0.23.4 (f41e1a044c8a84ea9fa8577fdd2eab92ec96de02): queries/injections.scm.
; A raw string's delimiter names its language: R"sql(...)sql".
(raw_string_literal
  delimiter: (raw_string_delimiter) @injection.language
  (raw_string_content) @injection.content)
