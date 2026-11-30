-- 默认不开启 nvim-tree；完全禁止内置 netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local function on_attach(bufnr)
	local api = require("nvim-tree.api")

	local function opts(desc)
		return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
	end

	-- 使用新版内置默认映射（替代旧版 default_on_attach）
	api.map.on_attach.default(bufnr)

	-- 交换 d / D：d 移入回收站，D 彻底删除
	-- vim.keymap.set("n", "d", api.fs.remove, opts("Delete"))
	-- vim.keymap.set("n", "D", api.fs.trash, opts("Trash"))
	vim.keymap.set("n", "d", api.fs.trash, opts("Trash"))
	vim.keymap.set("n", "D", api.fs.remove, opts("Delete"))
end

-- 文件浏览
return {
	"nvim-tree/nvim-tree.lua", -- 文档树
	dependencies = {
		"nvim-tree/nvim-web-devicons", -- 文档树图标
	},
	cmd = {
		"NvimTreeToggle",
		"NvimTreeFocus",
		"NvimTreeOpen",
		"NvimTreeFindFile",
		"NvimTreeCollapse",
	},
	keys = {
		{ "<leader>e", "<cmd>NvimTreeToggle<cr>", mode = "n", desc = "Nvimtree Toggle window" },
		{ "<leader>E", "<cmd>NvimTreeFocus<cr>", mode = "n", desc = "Nvimtree Focus window" },
	},
	init = function()
		-- NOTE: nvim-tree 已做 cmd/keys 懒加载，不能依赖它自带的 hijack_directories 来接管启动时的目录参数：
		--       从外部执行 `nvim <目录>`（如 `nvim ~/.config/nvim`）时，BufEnter 会早于插件加载触发，
		--       若不在这里提前拦截，只会打开一个空的目录 buffer，文件树不会自动显示。
		--       因此先监听一次 BufEnter/BufNewFile，遇到目录就立即加载 nvim-tree 并调用 open_on_directory 接管。
		local group = vim.api.nvim_create_augroup("NvimTreeDirHijack", { clear = true })
		vim.api.nvim_create_autocmd({ "BufEnter", "BufNewFile" }, {
			group = group,
			nested = true,
			callback = function(args)
				if vim.g.NvimTreeSetup == 1 then
					pcall(vim.api.nvim_del_augroup_by_name, "NvimTreeDirHijack")
					return
				end
				local name = vim.api.nvim_buf_get_name(args.buf)
				if name ~= "" and vim.fn.isdirectory(name) == 1 then
					pcall(vim.api.nvim_del_augroup_by_name, "NvimTreeDirHijack")
					require("lazy").load({ plugins = { "nvim-tree.lua" } })
					require("nvim-tree.actions.tree.open").open_on_directory(name)
				end
			end,
		})
	end,
	-- 新版已移除 system_open，s 键默认调用 Neovim 原生 vim.ui.open()
	-- WSL 若需配合 wsl-open（npm install -g wsl-open，https://github.com/4U6U57/wsl-open/），可自定义 vim.ui.open
	opts = {
		on_attach = on_attach,
		disable_netrw = true, -- 完全禁止内置 netrw
		view = {
			signcolumn = "no",
		},
		git = {
			enable = true,
		},
		modified = {
			enable = true,
			show_on_dirs = false,
			show_on_open_dirs = true,
		},
		update_focused_file = {
			enable = true,
			update_root = {
				enable = true,
			},
		},
		sort = {
			sorter = "case_sensitive",
		},
		renderer = {
			root_folder_label = false, -- 隐藏当前根目录地址显示
			highlight_git = "name",
			highlight_opened_files = "none",
			indent_markers = {
				enable = true,
			},
			icons = {
				-- signcolumn 列已关
				-- placement: "before", "after", "signcolumn", "right_align"
				git_placement = "right_align", -- 默认: before
				modified_placement = "after",
				hidden_placement = "after",
				diagnostics_placement = "right_align", -- 默认: signcolumn
				bookmarks_placement = "before", -- 默认: signcolumn
				show = {
					file = true,
					folder = true,
					folder_arrow = true,
					git = true,
					modified = true,
					hidden = false,
					diagnostics = true,
					bookmarks = true,
				},
				glyphs = {
					default = "",
					symlink = "",
					bookmark = "󰆤",
					modified = "[+]",
					folder = {
						default = "",
						open = "",
						symlink = "",
						symlink_open = "",
						arrow_open = "",
						arrow_closed = "",
					},
					git = {
						-- 默认: unstaged="✗", staged="✓", unmerged="", renamed="➜", untracked="★", deleted="", ignored="◌"
						unstaged = "󰄱",
						staged = "",
						unmerged = "",
						renamed = "󰁕",
						untracked = "",
						deleted = "✖",
						ignored = "",
					},
				},
			},
		},
		filters = {
			-- 隐藏 .文件（H 进行切换）
			dotfiles = false,
			git_ignored = false,
			-- 隐藏 node_modules 文件夹
			custom = { "node_modules" },
		},
		diagnostics = {
			enable = true,
			icons = {
				hint = "",
				info = "",
				warning = "",
				error = "",
			},
		},
		actions = {
			open_file = {
				-- 首次打开大小适配
				resize_window = true,
				-- 打开文件时关闭 tree
				quit_on_open = false,
			},
		},
	},
}

-- dark主题下
-- vim.cmd([[
--   highlight NvimTreeLspDiagnosticsError guifg=#c63629
--   highlight NvimTreeLspDiagnosticsWarning guifg=yellow
--
--   highlight NvimTreeGitNew guifg=#81b88b
--   highlight NvimTreeGitDirty guifg=#E2C08D
--   highlight NvimTreeGitDeleted guifg=#c74e39
--   highlight NvimTreeGitRenamed guifg=#73C991
--   highlight NvimTreeGitStaged guifg=#E2C08D
--   highlight NvimTreeGitIgnored guifg=#8C8C8C
--   highlight NvimTreeGitMerge guifg=#e4676b
-- ]])

-- light主题下
-- vim.cmd([[
--   highlight NvimTreeLspDiagnosticsError guifg=#c63629
--   highlight NvimTreeLspDiagnosticsWarning guifg=yellow
--
--   highlight NvimTreeGitNew guifg=#587c0c
--   highlight NvimTreeGitDirty guifg=#895503
--   highlight NvimTreeGitDeleted guifg=#ad0707
--   highlight NvimTreeGitRenamed guifg=#007100
--   highlight NvimTreeGitStaged guifg=#895503
--   highlight NvimTreeGitIgnored guifg=#ad0707
--   highlight NvimTreeGitMerge guifg=#e4676b
-- ]])
