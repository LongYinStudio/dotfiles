-- 快捷生成 class、function 等等注释
return {
	"danymat/neogen",
	cmd = "Neogen",
	keys = {
		{ "<leader>an", "<cmd>Neogen<CR>", desc = "Generate annotation [Neogen]" },
		{ "<leader>af", "<cmd>Neogen func<CR>", desc = "Annotate function [Neogen]" },
		{ "<leader>ac", "<cmd>Neogen class<CR>", desc = "Annotate class [Neogen]" },
		{ "<leader>at", "<cmd>Neogen type<CR>", desc = "Annotate type [Neogen]" },
		{ "<leader>aa", "<cmd>Neogen file<CR>", desc = "Annotate file [Neogen]" },
	},
	dependencies = "nvim-treesitter/nvim-treesitter",
	opts = { snippet_engine = "luasnip" },
}
