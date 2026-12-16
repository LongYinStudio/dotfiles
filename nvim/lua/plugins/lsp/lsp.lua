local servers = {
	lua_ls = {
		cmd = { "lua-language-server", "--locale=zh-cn" },
	},
	html = {},
	-- emmet_ls 太久没更新了 换
	emmet_language_server = {
		filetypes = {
			"css",
			"eruby",
			"html",
			"javascript",
			"javascriptreact",
			"less",
			"sass",
			"scss",
			"svelte",
			"pug",
			"typescriptreact",
			"vue",
		},
		init_options = {
			html = {
				options = {
					-- For possible options, see: https://github.com/emmetio/emmet/blob/master/src/config.ts#L79-L267
					["bem.enabled"] = true,
				},
			},
		},
	},
	cssls = {},
	vue_ls = {
		before_init = function(params)
			params.locale = "zh-cn" -- hover 显示中文
		end,
	},
	vtsls = {
		settings = {
			complete_function_calls = true,
			vtsls = {
				autoUseWorkspaceTsdk = true,
				enableMoveToFileCodeAction = true,
				experimental = {
					maxInlayHintLength = 30,
					completion = {
						enableServerSideFuzzyMatch = true,
					},
				},
				tsserver = {
					globalPlugins = {
						{
							name = "@vue/typescript-plugin",
							location = vim.fn.stdpath("data")
								.. "/mason/packages/vue-language-server/node_modules/@vue/language-server",
							languages = { "vue" },
							configNamespace = "typescript",
							enableForWorkspaceTypeScriptVersions = true,
						},
					},
				},
			},
			typescript = {
				tsserver = {
					-- 一些大型 TS 项目需要分配较多内存以避免 ts_ls 崩溃。若非开发这些项目中，应将这里注释。
					maxTsServerMemory = 8192,
				},
				updateImportsOnFileMove = { enabled = "always" },
				suggest = {
					completeFunctionCalls = true,
				},
				inlayHints = {
					enumMemberValues = { enabled = true },
					functionLikeReturnTypes = { enabled = true },
					parameterNames = { enabled = "literals" },
					parameterTypes = { enabled = true },
					propertyDeclarationTypes = { enabled = true },
					variableTypes = { enabled = true },
				},
				locale = "zh-CN",
			},
			javascript = {
				updateImportsOnFileMove = { enabled = "always" },
				suggest = {
					completeFunctionCalls = true,
				},
				inlayHints = {
					enumMemberValues = { enabled = true },
					functionLikeReturnTypes = { enabled = true },
					parameterNames = { enabled = "literals" },
					parameterTypes = { enabled = true },
					propertyDeclarationTypes = { enabled = true },
					variableTypes = { enabled = true },
				},
				locale = "zh-CN",
			},
		},
		filetypes = {
			"javascript",
			"javascriptreact",
			"javascript.jsx",
			"typescript",
			"typescriptreact",
			"typescript.tsx",
			"vue",
		},
	},
	clangd = {},
	jsonls = {
		-- 仅在 jsonls 真正启动时加载 schemastore，避免平时打开其他文件也加载完整 schema 目录
		before_init = function(_, config)
			config.settings = config.settings or {}
			config.settings.json = config.settings.json or {}
			config.settings.json.schemas = config.settings.json.schemas or {}
			vim.list_extend(config.settings.json.schemas, require("schemastore").json.schemas())
		end,
		settings = {
			json = {
				format = { enable = true },
				validate = { enable = true },
			},
		},
	},
	tailwindcss = {},
	bashls = {},
	dockerls = {},
	pyright = {},
	yamlls = {
		-- 仅在 yamlls 真正启动时加载 schemastore（需先安装 yaml-language-server）
		before_init = function(_, config)
			config.settings = config.settings or {}
			config.settings.yaml = config.settings.yaml or {}
			config.settings.yaml.schemas = vim.tbl_deep_extend(
				"force",
				config.settings.yaml.schemas or {},
				require("schemastore").yaml.schemas()
			)
		end,
		settings = {
			yaml = {
				schemaStore = {
					-- 关闭 yamlls 内置 schemaStore，改用 SchemaStore.nvim（置空 url 避免 TypeError）
					enable = false,
					url = "",
				},
			},
		},
	},
	tinymist = {},
}

-- 取消部分 lsp 的自动安装
local autoinstall_excluded_servers = { "dockerls", "tailwindcss", "pyright", "yamlls", "tinymist" }

return {
	{ "b0o/SchemaStore.nvim", lazy = true },
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		cmd = { "LspInfo", "LspStart", "LspStop", "LspRestart" },
		dependencies = {
			{
				"mason-org/mason.nvim",
				cmd = "Mason",
				opts = {
					ui = {
						border = "rounded",
						width = 0.8,
						height = 0.7,
						icons = {
							package_installed = "󰺧",
							package_pending = "",
							package_uninstalled = "󰺭",
						},
					},
				},
			},
			"mason-org/mason-lspconfig.nvim",
			{ "j-hui/fidget.nvim", opts = {} },
		},
		config = function()
			-- 1. 全局默认 capabilities（通过 vim.lsp.config("*", ...) 下发到所有服务器）
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
			if ok_cmp then
				capabilities = vim.tbl_deep_extend("force", capabilities, cmp_nvim_lsp.default_capabilities())
			end
			capabilities.textDocument.foldingRange = {
				dynamicRegistration = false,
				lineFoldingOnly = true,
			}
			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			-- 2. 注册各语言服务器的自定义配置（Neovim 0.11+ 原生 vim.lsp.config）
			for server_name, server_cfg in pairs(servers) do
				if not vim.tbl_isempty(server_cfg) then
					vim.lsp.config(server_name, server_cfg)
				end
			end

			-- 3. 通过 mason-lspconfig v2 自动安装并启用已安装的服务器（自动调用 vim.lsp.enable）
			require("mason-lspconfig").setup({
				ensure_installed = vim.tbl_filter(function(server_name)
					return not vim.tbl_contains(autoinstall_excluded_servers, server_name)
				end, vim.tbl_keys(servers)),
				automatic_enable = {
					-- 避免同时启用 ts_ls 与 vtsls 造成 TypeScript 服务冲突；jdtls 交由 nvim-jdtls 单独接管
					exclude = { "ts_ls", "jdtls" },
				},
			})

			-- 4. LspAttach 自动命令替代旧的 on_attach 回调
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
				callback = function(event)
					local client = vim.lsp.get_client_by_id(event.data.client_id)
					local bufnr = event.buf
					if not client then
						return
					end

					local nmap = function(keys, func, desc)
						if desc then
							desc = "LSP: " .. desc
						end
						vim.keymap.set("n", keys, func, { buffer = bufnr, desc = desc })
					end

					nmap("<leader>cr", vim.lsp.buf.rename, "Rename")
					nmap("<leader>ca", vim.lsp.buf.code_action, "Code Action")
					nmap("<leader>cs", function()
						require("telescope.builtin").lsp_document_symbols()
					end, "Document Symbols")
					nmap("gd", vim.lsp.buf.definition, "Goto Definition")
					nmap("gD", vim.lsp.buf.declaration, "Goto Declaration")
					nmap("gr", function()
						require("telescope.builtin").lsp_references()
					end, "Goto References")
					nmap("gI", function()
						require("telescope.builtin").lsp_implementations()
					end, "Goto Implementation")
					nmap("gt", function()
						require("telescope.builtin").lsp_type_definitions()
					end, "Goto Type Definition")

					-- Diagnostic keymaps
					nmap("<leader>cD", function()
						require("telescope.builtin").diagnostics()
					end, "Diagnostics")
					nmap("[d", function()
						vim.diagnostic.jump({ count = -1 })
					end, "Previous diagnostic")
					nmap("]d", function()
						vim.diagnostic.jump({ count = 1 })
					end, "Next diagnostic")
					nmap("[e", function()
						vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
					end, "Previous error")
					nmap("]e", function()
						vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
					end, "Next error")
					nmap("<leader>cd", vim.diagnostic.open_float, "Line diagnostics")
					nmap("<leader>cq", vim.diagnostic.setloclist, "Set Loc List")

					nmap("K", vim.lsp.buf.hover, "Hover Documentation")
					nmap("P", vim.lsp.buf.signature_help, "Signature Documentation")

					-- 内嵌提示（按当前 buffer 切换）
					if vim.lsp.inlay_hint and client:supports_method("textDocument/inlayHint") then
						nmap("<leader>ch", function()
							vim.lsp.inlay_hint.enable(
								not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }),
								{ bufnr = bufnr }
							)
						end, "Toggle Inlay Hint")
					end

					-- 格式化（优先走 conform，回退到 LSP）
					if client:supports_method("textDocument/formatting") then
						nmap("<leader>cf", function()
							local ok_conform, conform = pcall(require, "conform")
							if ok_conform then
								conform.format({ bufnr = bufnr, async = true, lsp_format = "fallback" })
							else
								vim.lsp.buf.format({ bufnr = bufnr })
							end
						end, "Format Buffer")
					end

					if client.name == "vtsls" then
						local lsp_utils = require("utils.lsp")
						nmap("gD", function()
							local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
							lsp_utils.execute({
								command = "typescript.goToSourceDefinition",
								arguments = { params.textDocument.uri, params.position },
								open = true,
							})
						end, "Goto Source Definition")
						nmap("gR", function()
							lsp_utils.execute({
								command = "typescript.findAllFileReferences",
								arguments = { vim.uri_from_bufnr(0) },
								open = true,
							})
						end, "File References")
						nmap("<leader>co", lsp_utils.action["source.organizeImports"], "Organize Imports")
						nmap("<leader>cM", lsp_utils.action["source.addMissingImports.ts"], "Add missing imports")
						nmap("<leader>cu", lsp_utils.action["source.removeUnused.ts"], "Remove unused imports")
						nmap("<leader>cF", lsp_utils.action["source.fixAll.ts"], "Fix all diagnostics")
						nmap("<leader>cV", function()
							lsp_utils.execute({ command = "typescript.selectTypeScriptVersion" })
						end, "Select TS workspace version")
					end
				end,
			})

			-- 5. 诊断样式配置
			vim.diagnostic.config({
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = " ",
						[vim.diagnostic.severity.WARN] = " ",
						[vim.diagnostic.severity.HINT] = " ",
						[vim.diagnostic.severity.INFO] = "󰬐 ",
					},
					texthl = {
						[vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
						[vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
						[vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
						[vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
					},
				},
				virtual_text = {
					prefix = "●",
				},
				underline = true,
				update_in_insert = false,
				severity_sort = false,
				virtual_lines = false,
			})
		end,
	},
}
