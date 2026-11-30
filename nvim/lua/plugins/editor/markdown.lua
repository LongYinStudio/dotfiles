return {
	{
		"iamcco/markdown-preview.nvim", -- 类似的 https://github.com/toppair/peek.nvim
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		ft = { "markdown" },
		build = "cd app && yarn install",
		-- 	config = function()
		-- 		-- vim.g.mkdp_browser = "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
		-- 		-- vim.g.mkdp_browser = "/mnt/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
		-- 		vim.g.mkdp_auto_close = 1
		-- 	end,
	},
	{
		"MeanderingProgrammer/render-markdown.nvim", -- 类似的 https://github.com/OXY2DEV/markview.nvim
		name = "render-markdown",
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
		ft = { "markdown" },
		cmd = { "RenderMarkdown" },
		keys = {
			{ "<leader>Tm", "<cmd>RenderMarkdown buf_toggle<cr>", ft = "markdown", desc = "Toggle Render Markdown" },
		},
		---@module 'render-markdown'
		---@type render.md.UserConfig
		opts = {
			latex = { enabled = false },
			completions = { lsp = { enabled = true } },
			heading = {
				icons = { "󰉫 ", "󰉬 ", "󰉭 ", "󰉮 ", "󰉯 ", "󰉰 " },
				signs = { "#1", "#2", "#3", "#4", "#5", "#6" },
			},
			pipe_table = {
				preset = "round",
			},
		},
	},
	{
		"Zeioth/markmap.nvim",
		enabled = function()
			return vim.fn.executable("markmap") == 1
		end,
		-- build = "npm install markmap-cli -g", -- install_dep.sh里安装
		cmd = { "MarkmapOpen", "MarkmapSave", "MarkmapWatch", "MarkmapWatchStop" },
		ft = { "markdown" },
		opts = {
			html_output = "/tmp/markmap.html", -- (default) Setting a empty string "" here means: [Current buffer path].html
			hide_toolbar = false, -- (default)
			grace_period = 3600000, -- (default) Stops markmap watch after 60 minutes. Set it to 0 to disable the grace_period.
		},
		config = function(_, opts)
			require("markmap").setup(opts)
		end,
	},
}
