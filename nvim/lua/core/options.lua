local opt = vim.opt

-- 字符编码
opt.encoding = "utf-8"
opt.fileencoding = "utf-8"

-- 行号
opt.relativenumber = true
opt.number = true

-- 缩进
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.autoindent = true

opt.wildmenu = true -- 补全增强
opt.modifiable = true -- 设置'modifiable'选项为true
opt.cursorline = true -- 光标行
opt.mouse:append("a") -- 启用鼠标
opt.clipboard:append("unnamedplus") -- 系统剪贴板
-- opt.undofile = true --持久化撤销

-- 自动换行
opt.wrap = false
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, { pattern = { "*.md", "*.txt" }, command = "setlocal wrap" })

-- 默认新窗口右和下
opt.splitright = true
opt.splitbelow = true

-- 搜索
opt.ignorecase = true
opt.smartcase = true

-- 折叠 nvim-ufo 插件
opt.foldmethod = "manual"
opt.foldcolumn = "1"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true
opt.fillchars = [[eob: ,fold: ,foldopen:,foldsep:│,foldinner:│,foldclose:]]

-- 外观
opt.termguicolors = true
opt.signcolumn = "yes"

-- 拼写检查 快捷键参考spell/cheatsheets.txt
opt.spell = false -- <leader>Ts 切换
opt.spelllang = { "en_us", "cjk" } -- 如果包含名称“cjk”，则排除东亚字符拼写检查
opt.spelloptions = "camel" -- 识别驼峰命名法
-- colorscheme 里定义拼写下划线的样式
