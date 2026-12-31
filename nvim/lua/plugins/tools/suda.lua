return {
	"LongYinStudio/suda.nvim",
	event = { "BufReadPre", "BufNewFile", "BufEnter" },
	cmd = { "SudaWrite", "SudaRead", "SudaEdit", "SudoWrite", "SudoRead", "SudoEdit" },
	opts = {},
}
