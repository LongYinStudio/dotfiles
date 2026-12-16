-- 边缘面板布局管理插件 (统一管理 NvimTree、ToggleTerm、Trouble、Overseer 等侧边/底部窗口)
return {
	"folke/edgy.nvim",
  enabled = false,
	event = "VeryLazy",
	init = function()
		vim.opt.laststatus = 3
		vim.opt.splitkeep = "screen"
	end,
	keys = {
		{
			"<leader>we",
			function()
				require("edgy").toggle()
			end,
			desc = "Edgy Toggle",
		},
		{
			"<leader>wE",
			function()
				require("edgy").select()
			end,
			desc = "Edgy Select Window",
		},
	},
	opts = {
		animate = {
			enabled = false,
		},
		left = {
			{
				title = "Explorer",
				ft = "NvimTree",
				size = { width = 30 },
			},
		},
		bottom = {
			{
				ft = "toggleterm",
				size = { height = 0.3 },
				-- 排除浮动终端窗口
				filter = function(_, win)
					return vim.api.nvim_win_get_config(win).relative == ""
				end,
			},
			{
				title = "Overseer",
				ft = "OverseerList",
				size = { height = 0.3 },
			},
			{
				title = "Trouble",
				ft = "trouble",
				filter = function(_, win)
					local pos = vim.w[win].trouble and vim.w[win].trouble.position
					return pos ~= "right"
				end,
			},
			{ ft = "qf", title = "QuickFix" },
			{
				ft = "help",
				size = { height = 20 },
				filter = function(buf)
					return vim.bo[buf].buftype == "help"
				end,
			},
		},
		right = {
			{
				title = "Trouble LSP",
				ft = "trouble",
				size = { width = 0.25 },
				filter = function(_, win)
					local pos = vim.w[win].trouble and vim.w[win].trouble.position
					return pos == "right"
				end,
			},
		},
	},
}
