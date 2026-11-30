return {
	"ziontee113/icon-picker.nvim",
	cmd = { "IconPickerNormal", "IconPickerYank", "IconPickerInsert" },
	keys = {
		{ "<Leader>ii", "<cmd>IconPickerNormal<cr>", desc = "Icon Picker Normal" },
		{ "<Leader>iy", "<cmd>IconPickerYank<cr>", desc = "Icon Picker Yank" }, -- Yank the selected icon into register
		{ "<A-i>", "<cmd>IconPickerInsert<cr>", mode = "i", desc = "Icon Picker Insert" },
	},
	dependencies = {
		"stevearc/dressing.nvim",
		"nvim-telescope/telescope.nvim",
	},
	opts = { disable_legacy_commands = true },
}
