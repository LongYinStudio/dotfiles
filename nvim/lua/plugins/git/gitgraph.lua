-- Git 提交历史可视化图表 (支持与 diffview.nvim 联动查看提交差异)
return {
	"isakbm/gitgraph.nvim",
	dependencies = { "sindrets/diffview.nvim" },
	keys = {
		{
			"<leader>gG",
			function()
				require("gitgraph").draw({}, { all = true, max_count = 5000 })
			end,
			desc = "GitGraph",
		},
	},
	opts = {
		symbols = {
			merge_commit = "M",
			commit = "*",
		},
		format = {
			timestamp = "%Y-%m-%d %H:%M",
			fields = { "hash", "timestamp", "author", "branch_name", "tag" },
		},
		hooks = {
			-- 回车选中单个 commit 时用 Diffview 打开该次提交的变更
			on_select_commit = function(commit)
				vim.notify("DiffviewOpen " .. commit.hash .. "^!")
				vim.cmd(":DiffviewOpen " .. commit.hash .. "^!")
			end,
			-- 可视模式或范围选中两个 commit 时用 Diffview 对比区间变更
			on_select_range_commit = function(from, to)
				vim.notify("DiffviewOpen " .. from.hash .. "~1.." .. to.hash)
				vim.cmd(":DiffviewOpen " .. from.hash .. "~1.." .. to.hash)
			end,
		},
	},
}
