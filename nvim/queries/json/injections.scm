; extends

; package.json 的 "scripts" 字段值自动注入 Bash 语法高亮
(pair
  key: (string
    (string_content) @_key)
  value: (object
    (pair
      value: (string
        (string_content) @injection.content)))
  (#eq? @_key "scripts")
  (#set! injection.language "bash"))
