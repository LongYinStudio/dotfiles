return {
	"petertriho/nvim-scrollbar",
	enabled = not vim.g.vscode,
	event = "VeryLazy",
	opts = {
		marks = {
			Search = { highlight = { fg = "#C9A554" } },
			Error = { highlight = { fg = "#685742" } },
			Warn = { highlight = { fg = "#B36D43" } },
			Info = { highlight = { fg = "#5f875f" } },
			Hint = { highlight = { fg = "#5f875f" } },
			Misc = { highlight = { fg = "#bb7744" } },
			Cursor = { text = { " " }, highlight = { fg = "#222222" } },
		},
		scrollbar = {
			visibility = "active",
			thumb = {
				blend = 0,
				text = " ",
				highlight = { bg = "#1c1c1c", ctermbg = 234 },
			},
		},
	},
}
