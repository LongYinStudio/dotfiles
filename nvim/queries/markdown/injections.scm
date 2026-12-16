; extends

; Markdown / MDX 顶层 import / export 语句自动注入 TSX 语法高亮
(((inline) @_inline
  (#match? @_inline "^\(import\|export\)")) @injection.content
  (#set! injection.language "tsx"))
