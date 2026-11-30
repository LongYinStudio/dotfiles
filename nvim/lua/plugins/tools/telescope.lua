-- 全局搜索
-- 进入 telescope 页面默认是插入模式，按 <Esc> 回到正常模式后可用 j/k 移动、l 打开、q 关闭
return {
	"nvim-telescope/telescope.nvim",
	cmd = "Telescope",
	dependencies = {
		"nvim-lua/plenary.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
	},
	keys = {
		{ "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Telescope Find Files" },
		{ "<leader>fw", "<cmd>Telescope live_grep<cr>", desc = "Telescope Live Grep" }, -- 环境里要安装 ripgrep
		{ "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Telescope Find Buffers" },
		{ "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Telescope Help Tags" },
		{
			"<leader>fa",
			"<cmd>Telescope find_files follow=true no_ignore=true hidden=true<cr>",
			desc = "Telescope Find all files",
		},
		{
			"<leader>ft",
			function()
				require("telescope.builtin").colorscheme({ enable_preview = true, ignore_builtins = true })
			end,
			desc = "Telescope find themes",
		},
		{ "<leader>fo", "<cmd>Telescope oldfiles<cr>", desc = "Telescope find oldfiles" },
		{ "<leader>gb", "<cmd>Telescope git_branches<cr>", desc = "Telescope Git branches" },
		{ "<leader>gc", "<cmd>Telescope git_commits<cr>", desc = "Telescope Git commits (repository)" },
		{ "<leader>gC", "<cmd>Telescope git_bcommits<cr>", desc = "Telescope Git commits (current file)" },
		{ "<leader>gt", "<cmd>Telescope git_status<cr>", desc = "Telescope Git status" },
	},
	opts = function()
		local actions = require("telescope.actions")
		local action_layout = require("telescope.actions.layout")
		return {
			defaults = {
				prompt_prefix = "  ",
				selection_caret = "▍ ",
				path_display = { "truncate" },
				file_ignore_patterns = { "^%.git/", "/%.git/" },
				layout_config = {
					preview_cutoff = 100, -- 预览窗口显示所需的最小列数
				},
				mappings = {
					n = {
						["q"] = actions.close,
						["l"] = actions.file_edit,
					},
					i = {
						["<M-p>"] = action_layout.toggle_preview,
					},
				},
			},
			extensions = {
				fzf = {
					fuzzy = true,
					override_generic_sorter = true,
					override_file_sorter = true,
					case_mode = "smart_case",
				},
			},
		}
	end,
	config = function(_, opts)
		local telescope = require("telescope")
		telescope.setup(opts)
		telescope.load_extension("fzf")
	end,
}
