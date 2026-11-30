local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	spec = {
		-- import your plugins
		{ import = "plugins" },
		{ import = "plugins/ui" },
		{ import = "plugins/editor" },
		{ import = "plugins/lsp" },
		{ import = "plugins/tools" },
		{ import = "plugins/git" },
		{ import = "plugins/completion" },
		{ import = "plugins/dap" },
	},
	-- colorscheme that will be used when installing plugins.
	install = {
		-- install missing plugins on startup. This doesn't increase startup time.
		missing = true,
		-- try to load one of these colorschemes when starting an installation during startup
		-- colorscheme = { "onedark" },
	},
	-- automatically check for plugin updates
	checker = { enabled = false },
	ui = {
		border = "rounded",
		title = "Plugin Manager",
		title_pos = "center",
	},
	-- 注意：rest.nvim 依赖 luarocks（lazy-rocks/rest.nvim），不要设置 rocks.enabled = false
	performance = {
		rtp = {
			-- 禁用不需要的 Neovim 内置插件，加快启动（netrw 已由 nvim-tree 替代）
			disabled_plugins = {
				"gzip",
				"netrwPlugin",
				"tarPlugin",
				"tohtml",
				"tutor",
				"zipPlugin",
			},
		},
	},
})
