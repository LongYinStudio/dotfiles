-- Neovim 0.13+ 原生多光标配置 (:help multicursor)
-- 常用内置快捷键:
--   Q              在当前位置切换光标 (1Q 添加, 2Q 删除)
--   {Visual}Q      在选区每一行放置光标 (同时开启 follow 模式)
--   zq{motion}     从当前位置到文件末尾按 motion 放置光标 (如 zq*, zqgn, zqw)
--   {Visual}zq{m}  在选区范围内按 motion 放置光标 (如 vipzqj, vipzq*)
--   <C-LeftMouse>  鼠标点击切换光标
--   q=             切换 follow 模式 (光标相对移动同步到所有光标)
--   ]C / [C        跳转到下/上一个光标 (]CQ 可逐个删除)
--   gQ             恢复上一次多光标会话
--   g<C-a>         在每个光标处插入递增数字

if vim.fn.has("nvim-0.13") == 0 then
	return
end

local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")

local function is_active()
	return #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, { limit = 1 }) > 0
end

local function clear_cursors()
	vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end

-- Normal 模式下 <Esc> 清除多光标并取消搜索高亮
vim.keymap.set("n", "<Esc>", function()
	if is_active() then
		clear_cursors()
	end
	vim.cmd.nohlsearch()
end, { desc = "Clear multicursors and hlsearch" })

-- <C-n>: 类似 vim-visual-multi / VSCode Ctrl+D，逐个添加下一个匹配项的光标
vim.keymap.set("n", "<C-n>", function()
	local pattern
	if not is_active() then
		local word = vim.fn.expand("<cword>")
		if word == "" then
			return
		end
		pattern = "\\V\\<" .. vim.fn.escape(word, "\\") .. "\\>"
		vim.fn.setreg("/", pattern)
		-- 对齐到当前单词开头
		vim.fn.search(pattern, "bcW")
	else
		pattern = vim.fn.getreg("/")
		if pattern == "" then
			return
		end
	end
	vim.cmd("normal! 1Q")
	vim.fn.search(pattern, "w")
end, { desc = "Multicursor: add next match" })

-- Visual 模式下 <C-n>: 按当前选中文本逐个添加下一个匹配项
vim.keymap.set("x", "<C-n>", function()
	local pos_v = vim.fn.getpos("v")
	local pos_dot = vim.fn.getpos(".")
	local lines = vim.fn.getregion(pos_v, pos_dot, { type = vim.fn.mode() })
	local text = table.concat(lines, "\n")
	if text == "" then
		return
	end

	local pattern = "\\V" .. vim.fn.escape(text, "\\"):gsub("\n", "\\n")
	vim.fn.setreg("/", pattern)

	-- 退出 Visual 模式并回到选区起点
	vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
	local start_pos = (pos_v[2] < pos_dot[2] or (pos_v[2] == pos_dot[2] and pos_v[3] <= pos_dot[3]))
			and pos_v
		or pos_dot
	vim.api.nvim_win_set_cursor(0, { start_pos[2], start_pos[3] - 1 })

	vim.cmd("normal! 1Q")
	vim.fn.search(pattern, "w")
end, { desc = "Multicursor: add next visual match" })

-- <C-S-Up> / <C-S-Down>: 向上/向下添加光标
vim.keymap.set("n", "<C-S-Up>", function()
	vim.cmd("normal! 1Qk")
end, { desc = "Multicursor: add cursor up" })

vim.keymap.set("n", "<C-S-Down>", function()
	vim.cmd("normal! 1Qj")
end, { desc = "Multicursor: add cursor down" })
