-- 自动补全
return {
	"hrsh7th/nvim-cmp",
	event = {
		"InsertEnter",
		"CmdlineEnter",
	},
	dependencies = {
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-path",
		"hrsh7th/cmp-cmdline",
		"saadparwaiz1/cmp_luasnip",
		{
			"L3MON4D3/LuaSnip",
			dependencies = {
				"rafamadriz/friendly-snippets",
			},
		},
		"hrsh7th/cmp-nvim-lsp-signature-help",
		"hrsh7th/cmp-buffer",
		"lukas-reineke/cmp-rg",
		"onsails/lspkind.nvim",
	},
	opts = function(_, opts)
		local cmp = require("cmp")
		local luasnip = require("luasnip")
		local lspkind = require("lspkind")

		local source_mapping = {
			lazydev = "[LazyDev]",
			buffer = "[Buf]",
			cmdline = "[Cmd]",
			git = "[Git]",
			latex_symbols = "[Latex]",
			luasnip = "[LuaSnip]",
			nvim_lsp = "[LSP]",
			nvim_lsp_signature_help = "[Sig]",
			path = "[Path]",
			async_path = "[Path]",
			rg = "[Rg]",
			spell = "[Spell]",
			vim_dadbod_completion = "[DB]",
			zsh = "[Zsh]",
		}

		opts.sources = vim.list_extend(
			opts.sources or {},
			cmp.config.sources({
				{ name = "nvim_lsp" },
				{ name = "luasnip" },
				{ name = "path" },
				{ name = "nvim_lsp_signature_help" },
				{ name = "buffer", keyword_length = 2, max_item_count = 8 },
				{ name = "rg", keyword_length = 3, max_item_count = 5 },
			})
		)

		return vim.tbl_deep_extend("force", opts, {
			snippet = {
				expand = function(args)
					luasnip.lsp_expand(args.body)
				end,
			},
			window = {
				completion = {
					border = "rounded",
					winhighlight = "Normal:CmpDocumentation,FloatBorder:CmpDocumentation,Search:None",
				},
				documentation = {
					border = "rounded",
					winhighlight = "Normal:CmpDocumentation,FloatBorder:CmpDocumentation,Search:None",
				},
			},
			mapping = cmp.mapping.preset.insert({
				["<C-b>"] = cmp.mapping.scroll_docs(-4),
				["<C-f>"] = cmp.mapping.scroll_docs(4),
				["<C-e>"] = cmp.mapping.abort(),
				["<CR>"] = cmp.mapping.confirm({ select = false }),

				["<Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_next_item()
					elseif luasnip.expand_or_locally_jumpable() then
						luasnip.expand_or_jump()
					else
						fallback()
					end
				end, { "i", "s" }),

				["<S-Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_prev_item()
					elseif luasnip.locally_jumpable(-1) then
						luasnip.jump(-1)
					else
						fallback()
					end
				end, { "i", "s" }),
			}),
			experimental = {
				ghost_text = true, -- 提示显示第一项全部，灰色显示后半部分
			},
			formatting = {
				fields = { "kind", "abbr", "menu" },
				format = function(entry, vim_item)
					vim_item.kind = lspkind.symbolic(vim_item.kind, { mode = "symbol" })
					vim_item.menu = source_mapping[entry.source.name] or ("[" .. entry.source.name .. "]")
					if vim.fn.strchars(vim_item.abbr) > 50 then
						vim_item.abbr = vim.fn.strcharpart(vim_item.abbr, 0, 49) .. "…"
					end
					return vim_item
				end,
				expandable_indicator = true,
			},
			sorting = {
				priority_weight = 1,
				comparators = {
					cmp.config.compare.exact,
					cmp.config.compare.recently_used,
					cmp.config.compare.kind,
					cmp.config.compare.score,
					cmp.config.compare.order,
					cmp.config.compare.offset,
					cmp.config.compare.length,
					cmp.config.compare.sort_text,
				},
			},
		})
	end,
	config = function(_, opts)
		local cmp = require("cmp")

		local snippets_path = vim.fn.stdpath("config") .. "/snippets" -- 必须用绝对路径，否则依赖启动时的工作目录
		require("luasnip.loaders.from_vscode").lazy_load()
		require("luasnip.loaders.from_snipmate").lazy_load({ paths = { snippets_path } })
		require("luasnip.loaders.from_lua").lazy_load({ paths = { snippets_path } })

		cmp.setup(opts)

		-- 命令行补全支持上下方向键与 Tab/Shift-Tab
		local cmdline_mapping = cmp.mapping.preset.cmdline({
			["<Down>"] = {
				c = function(fallback)
					if cmp.visible() then
						cmp.select_next_item()
					else
						fallback()
					end
				end,
			},
			["<Up>"] = {
				c = function(fallback)
					if cmp.visible() then
						cmp.select_prev_item()
					else
						fallback()
					end
				end,
			},
		})

		cmp.setup.cmdline({ "/", "?" }, {
			mapping = cmdline_mapping,
			sources = {
				{ name = "buffer" },
			},
		})
		cmp.setup.cmdline(":", {
			mapping = cmdline_mapping,
			sources = cmp.config.sources({
				{ name = "path" },
			}, {
				{ name = "cmdline" },
			}),
		})
	end,
}
