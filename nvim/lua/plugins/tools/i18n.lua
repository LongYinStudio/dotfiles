return {
	"yelog/i18n.nvim",
	enabled = function()
		return not vim.g.vscode
	end,
	event = "VeryLazy",
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-telescope/telescope.nvim",
	},
	opts = {
		-- 检测到国际化项目时自动启用（也可手动执行 :I18nEnable / :I18nDisable）
		activation = "auto",

		-- 默认语言列表（首个为默认展示语言，可用 <leader>ln 循环切换）
		-- 注：若项目使用 zh.json / en.json，可改为 { "zh", "en" } 或在项目根目录建 .i18nrc.json 覆盖
		locales = { "zh-CN", "en-US" },

		-- 常见翻译文件路径模板（{locales} 会自动替换为上面的语言名）
		sources = {
			"src/locales/{locales}.json",
			"src/locales/{locales}.ts",
			"src/locales/{locales}.js",
			"src/locales/{locales}/index.ts",
			"src/i18n/{locales}.json",
			"src/lang/{locales}.json",
			"locales/{locales}.json",
			"locales/{locales}.yml",
		},

		-- 匹配代码中的翻译函数名（如 t('key'), $t('key')）
		func_pattern = { "t", "$t" },

		display = {
			-- 可选: 'both' | 'translation' | 'translation_conceal' | 'origin'
			show_mode = "both",
		},
	},
	keys = {
		{
			"<leader>ln",
			"<cmd>I18nNextLocale<CR>",
			desc = "i18n: 切换显示语言",
		},
		{
			"<leader>lp",
			"<cmd>I18nShowTranslations<CR>",
			desc = "i18n: 查看当前 Key 所有翻译",
		},
		{
			"<leader>lt",
			"<cmd>I18nToggleTranslation<CR>",
			desc = "i18n: 开关行内翻译",
		},
		{
			"<leader>lo",
			"<cmd>I18nToggleOrigin<CR>",
			desc = "i18n: 开关显示原始 Key",
		},
		{
			"<leader>ld",
			function()
				if not require("i18n").i18n_definition() then
					require("i18n").i18n_definition_next_locale()
				end
			end,
			desc = "i18n: 跳转到翻译定义",
		},
		{
			"<leader>lu",
			function()
				require("i18n").i18n_key_usages()
			end,
			desc = "i18n: 查找 Key 引用位置",
		},
	},
}
