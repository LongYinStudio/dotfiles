require("core.autocmds")
require("core.options")
require("core.keymaps")
require("core.multicursor")

-- 插件管理
require("core.lazy")

-- 其他
require("others.wsl")
require("others.neovide")

-- 修改高亮
require("core.highlights")

-- if vim.g.vscode then
--   vim.notify("使用vscode")
-- end