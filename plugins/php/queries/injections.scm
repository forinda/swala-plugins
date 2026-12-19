; From tree-sitter/tree-sitter-php v0.25.2 (c1e13490bd656b8869cd47e6f74997ed46750a08): queries/injections.scm
; then queries/injections-text.scm, as its tree-sitter.json lists them for the php grammar: the HTML
; around <?php ?> as HTML, a heredoc by its end marker (its text is in named children: included). phpdoc has no grammar in swala: plain.

((comment) @injection.content
  (#set! injection.language "phpdoc"))

(heredoc
  (heredoc_body) @injection.content
  (heredoc_end) @injection.language
  (#set! injection.include-children))

(nowdoc
  (nowdoc_body) @injection.content
  (heredoc_end) @injection.language
  (#set! injection.include-children))

((text) @injection.content
 (#set! injection.language "html")
 (#set! injection.combined))
