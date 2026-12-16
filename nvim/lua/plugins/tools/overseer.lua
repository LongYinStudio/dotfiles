-- 任务运行与管理插件 (支持 Makefile / npm / cargo / VSCode tasks.json 等)
return {
	"stevearc/overseer.nvim",
	cmd = {
		"OverseerOpen",
		"OverseerClose",
		"OverseerToggle",
		"OverseerSaveBundle",
		"OverseerLoadBundle",
		"OverseerDeleteBundle",
		"OverseerRunCmd",
		"OverseerRun",
		"OverseerInfo",
		"OverseerBuild",
		"OverseerQuickAction",
		"OverseerTaskAction",
		"OverseerClearCache",
	},
	keys = {
		{ "<leader>oo", "<cmd>OverseerToggle<cr>", desc = "Toggle Task List" },
		{ "<leader>or", "<cmd>OverseerRun<cr>", desc = "Run Task" },
		{ "<leader>oa", "<cmd>OverseerTaskAction<cr>", desc = "Task Action" },
		{ "<leader>oq", "<cmd>OverseerQuickAction<cr>", desc = "Quick Action" },
		{ "<leader>ob", "<cmd>OverseerBuild<cr>", desc = "Build Task" },
		{ "<leader>oi", "<cmd>OverseerInfo<cr>", desc = "Overseer Info" },
	},
	opts = {},
}
