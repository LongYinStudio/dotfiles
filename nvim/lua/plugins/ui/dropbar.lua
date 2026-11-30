return {
	"Bekaboo/dropbar.nvim",
	event = { "BufReadPost", "BufNewFile" },
	opts = {
		bar = {
			enable = function(buf, win, _)
				return vim.fn.win_gettype(win) == ""
					and not vim.api.nvim_win_get_config(win).zindex
					and vim.wo[win].winbar == ""
					and vim.bo[buf].buftype == ""
					and vim.api.nvim_buf_get_name(buf) ~= ""
					and not vim.wo[win].diff
			end,
			sources = function(buf, _)
				local sources = require("dropbar.sources")
				local utils = require("dropbar.utils")
				if vim.bo[buf].ft == "markdown" then
					return {
						sources.path,
						utils.source.fallback({
							sources.treesitter,
							sources.markdown,
							sources.lsp,
						}),
					}
				end
				return {
					sources.path,
					utils.source.fallback({
						sources.lsp,
						sources.treesitter,
					}),
				}
			end,
		},
	},
}
