return {
	-- 函数参数提示（浮窗已交由 cmp-nvim-lsp-signature-help 与 `P` 键处理，避免与 lsp_signature.lua:618 冲突报错）
	"ray-x/lsp_signature.nvim",
	event = "LspAttach",
	opts = {
		floating_window = false,
		hint_enable = true,
	},
}
