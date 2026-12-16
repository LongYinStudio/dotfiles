return {
	"antosha417/nvim-lsp-file-operations", -- 自动修改引用（如：修改vue组件名）
	event = "User NvimTreeSetup", -- 等 nvim-tree 实际打开并完成 setup 后再加载，避免启动时把 nvim-tree 提前拉起
	dependencies = {
		"nvim-lua/plenary.nvim",
	},
	config = function()
		require("lsp-file-operations").setup()
	end,
}
