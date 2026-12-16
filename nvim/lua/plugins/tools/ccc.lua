-- 颜色选择器与格式转换插件 (HEX / RGB / HSL / OKLCH 等)
-- NOTE: 颜色高亮已由 nvim-highlight-colors 负责，此处默认不开启 ccc 内置高亮以避免重复
return {
	"uga-rosa/ccc.nvim",
	cmd = { "CccPick", "CccConvert", "CccHighlighterEnable", "CccHighlighterDisable", "CccHighlighterToggle" },
	keys = {
		{ "<leader>Cp", "<cmd>CccPick<cr>", desc = "Color Pick" },
		{ "<leader>Cc", "<cmd>CccConvert<cr>", desc = "Color Convert" },
		{ "<leader>Ct", "<cmd>CccHighlighterToggle<cr>", desc = "Toggle Color Highlighter" },
	},
	opts = {
		highlighter = {
			auto_enable = false,
			lsp = true,
		},
	},
}
