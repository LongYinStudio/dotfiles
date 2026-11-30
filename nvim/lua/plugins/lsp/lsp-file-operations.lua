return {
	"antosha417/nvim-lsp-file-operations", -- 自动修改引用（如：修改vue组件名）
	event = "VeryLazy", -- 必须懒加载，否则它会把依赖项 nvim-tree.lua 在启动时强行提前拉起
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-tree.lua",
	},
	config = function()
		require("lsp-file-operations").setup()
	end,
}
