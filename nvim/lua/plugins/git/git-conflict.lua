-- Git 冲突高亮与快捷解决
-- 不启用插件自带的 co/ct/cb/c0（会与 keymaps.lua 的 c -> "_c 及 nvim-surround 的 cs 冲突，且仅在激活冲突后才临时挂载）
-- 统一改用 <leader>gx 前缀与 [x / ]x：始终可用且在 which-key 中直接可见
return {
	"akinsho/git-conflict.nvim",
	version = "*",
	-- 必须在 BufRead 之前加载，才能挂载插件内部的 VimEnter/BufRead 冲突扫描与 .git watcher
	event = { "BufReadPre", "BufNewFile" },
	cmd = {
		"GitConflictChooseOurs",
		"GitConflictChooseTheirs",
		"GitConflictChooseBoth",
		"GitConflictChooseNone",
		"GitConflictNextConflict",
		"GitConflictPrevConflict",
		"GitConflictListQf",
		"GitConflictRefresh",
	},
	keys = {
		{ "<leader>gxo", "<cmd>GitConflictChooseOurs<cr>", mode = { "n", "v" }, desc = "Conflict: Choose Ours" },
		{ "<leader>gxt", "<cmd>GitConflictChooseTheirs<cr>", mode = { "n", "v" }, desc = "Conflict: Choose Theirs" },
		{ "<leader>gxb", "<cmd>GitConflictChooseBoth<cr>", mode = { "n", "v" }, desc = "Conflict: Choose Both" },
		{ "<leader>gx0", "<cmd>GitConflictChooseNone<cr>", mode = { "n", "v" }, desc = "Conflict: Choose None" },
		{ "<leader>gxl", "<cmd>GitConflictListQf<cr>", desc = "Conflict: List Quickfix" },
		{ "<leader>gxr", "<cmd>GitConflictRefresh<cr>", desc = "Conflict: Refresh" },
		{ "[x", "<cmd>GitConflictPrevConflict<cr>", desc = "Previous Conflict" },
		{ "]x", "<cmd>GitConflictNextConflict<cr>", desc = "Next Conflict" },
	},
	opts = {
		default_mappings = false,
		default_commands = true,
		disable_diagnostics = false, -- v2.1.0 内部仍调用已弃用的 vim.diagnostic.disable，保持 false 避免 Neovim 0.12 弃用警告
		list_opener = "copen",
	},
	config = function(_, opts)
		require("git-conflict").setup(opts)
		-- 插件内置 autocmd 只检查 cwd/.git；若从仓库外路径启动打开文件，补一次按 buffer 路径的刷新
		if not vim.uv.fs_stat(vim.fn.getcwd() .. "/.git") then
			vim.schedule(function()
				pcall(vim.cmd, "GitConflictRefresh")
			end)
		end
	end,
}
