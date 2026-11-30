return {
	"Weissle/persistent-breakpoints.nvim",
	event = "BufReadPost",
	opts = {
		save_dir = vim.fn.stdpath("data") .. "/nvim_checkpoints",
		load_breakpoints_event = { "BufReadPost" },
		perf_record = false,
	},
}
