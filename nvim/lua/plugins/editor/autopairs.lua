-- 自动补全括号
return {
	"windwp/nvim-autopairs",
	event = "InsertEnter",
	opts = {
		check_ts = true,
		fast_wrap = {},
		disable_filetype = { "TelescopePrompt", "spectre_panel", "snacks_picker_input", "DressingInput" },
	},
	config = function(_, opts)
		require("nvim-autopairs").setup(opts)

		-- 补全确认后自动带上括号
		local ok_cmp, cmp = pcall(require, "cmp")
		if ok_cmp then
			local cmp_autopairs = require("nvim-autopairs.completion.cmp")
			cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
		end
	end,
}
