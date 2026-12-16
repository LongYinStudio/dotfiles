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
opt.autoread = true -- 自动重载外部修改的文件（0.13+ 默认开启，基于文件监听实时检测）
opt.cursorline = true -- 光标行
opt.mouse:append("a") -- 启用鼠标
opt.clipboard:append("unnamedplus") -- 系统剪贴板
-- opt.undofile = true --持久化撤销

-- 自动换行（markdown/text 等文本文件由 autocmds.lua 按 FileType 局部开启）
opt.wrap = false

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
