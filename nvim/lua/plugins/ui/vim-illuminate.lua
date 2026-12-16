-- 高亮相同字符
return {
	"RRethy/vim-illuminate",
	event = { "BufReadPost", "BufNewFile" },
	config = function()
		require("illuminate").configure({
			min_count_to_highlight = 2,
			delay = 160,
			providers = { "lsp", "treesitter" },
		})
	end,
}
