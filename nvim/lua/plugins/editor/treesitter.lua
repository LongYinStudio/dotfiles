-- 语法高亮（nvim-treesitter 已切换到 main 分支重写版的新 API，需 nvim 0.12+）
-- NOTE: parser 出问题可执行 :TSUpdate[!] <name> 强制更新/重装，:TSInstall <name> 补装
-- NOTE: 依赖系统级 tree-sitter-cli（>=0.26.1，用包管理器装，不能用 npm 版）、tar、curl、C 编译器
return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- 官方明确不支持懒加载
		build = ":TSUpdate",
		config = function()
			-- 新 API 没有 ensure_installed；先比对已安装的 parser，仅在有缺失时异步补装，避免每次启动加载安装器
			local ensure_installed = {
				"bash",
				"c",
				"cmake",
				"cpp",
				"css",
				"git_config",
				"git_rebase",
				"gitcommit",
				"gitignore",
				"go",
				"html",
				"http",
				"hurl",
				"java",
				"javascript",
				"jq",
				"jsdoc",
				"json",
				"json5",
				"lua",
				"luadoc",
				"markdown",
				"markdown_inline",
				"python",
				"query",
				"regex",
				"rust",
				"scss",
				"sql",
				"tsx",
				"typescript",
				"vim",
				"vimdoc",
				"vue",
				"yaml",
			}

			vim.schedule(function()
				local installed = require("nvim-treesitter").get_installed("parsers")
				local installed_set = {}
				for _, lang in ipairs(installed) do
					installed_set[lang] = true
				end
				local missing = vim.tbl_filter(function(lang)
					return not installed_set[lang]
				end, ensure_installed)
				if #missing > 0 then
					require("nvim-treesitter").install(missing)
				end
			end)

			-- 新 API 不再内置 highlight 模块，需按 FileType 手动启动（buf 已激活或超大文件则跳过）
			local max_filesize = 512 * 1024 -- 512 KB，避免打开压缩/超大文件时解析卡顿
			local group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true })
			vim.api.nvim_create_autocmd("FileType", {
				group = group,
				desc = "Start treesitter highlighting",
				callback = function(args)
					if vim.treesitter.highlighter.active[args.buf] then
						return
					end
					local name = vim.api.nvim_buf_get_name(args.buf)
					if name ~= "" then
						local ok, stats = pcall(vim.uv.fs_stat, name)
						if ok and stats and stats.size > max_filesize then
							return
						end
					end
					pcall(vim.treesitter.start, args.buf)
					-- 可选（官方标注为实验性）：启用 treesitter 缩进
					-- vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end,
			})
		end,
	},
}
