-- 格式化
return {
	{
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		cmd = { "ConformInfo", "InstallAllFormatter" },
		keys = {
			{
				"<leader>cf",
				function()
					require("conform").format({ async = true, lsp_format = "fallback" })
				end,
				mode = { "n", "v" },
				desc = "Format Buffer",
			},
		},
		init = function()
			vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
		end,
		config = function()
			require("conform").setup({
				-- format_on_save = {
				-- 	timeout_ms = 500,
				-- 	-- lsp_fallback = false,
				-- 	lsp_format = "fallback",
				-- },
				format_on_save = function(bufnr)
					local bufname = vim.api.nvim_buf_get_name(bufnr)

					-- 如果路径中包含 /hypr/，则跳过保存时格式化
					if bufname:match("/hypr/") then
						return nil
					end

					return {
						timeout_ms = 500,
						lsp_format = "fallback",
					}
				end,
				formatters_by_ft = {
					vue = { "prettier" },
					javascript = { "prettier" },
					javascriptreact = { "prettier" },
					typescript = { "prettier" },
					typescriptreact = { "prettier" },
					json = { "prettier" },
					jsonc = { "prettier" },
					html = { "prettier" },
					yaml = { "prettier" },
					xml = { "prettier" },
					xhtml = { "prettier" },
					markdown = { "prettier" },
					css = { "prettier", "stylelint" },
					scss = { "prettier" },
					sass = { "prettier" },
					less = { "prettier" },
					lua = { "stylua" },
					c = { "clang_format" },
					cpp = { "clang_format" },
					rust = { "rustfmt" }, --  rustfmt 得由rustup安装 不能用mason (rustup component add rustfmt)
					sh = { "shfmt" },
					bash = { "shfmt" },
					zsh = { "shfmt" },
					java = { "google-java-format", "clang_format", stop_after_first = true }, -- google-java-format 不自动安装
					-- typst = { "typstfmt" },
				},
			})
			vim.api.nvim_create_user_command("InstallAllFormatter", function()
				local packages = { "google-java-format" }
				vim.cmd("MasonInstall " .. table.concat(packages, " "))
			end, {})
		end,
	},
}
