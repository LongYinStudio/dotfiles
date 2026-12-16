return {
	"sontungexpt/url-open",
	keys = {
		{
			"<leader>uo",
			function()
				require("url-open").open_url_under_cursor()
			end,
			desc = "Open URL under cursor",
		},
	},
}
