-- Treesitter 语义文本对象、跳转与参数交换（配合 nvim-treesitter main 分支使用 main 分支）
return {
	"nvim-treesitter/nvim-treesitter-textobjects",
	branch = "main",
	event = { "BufReadPost", "BufNewFile" },
	dependencies = { "nvim-treesitter/nvim-treesitter" },
	opts = {
		select = {
			lookahead = true, -- 自动向前查找最近的匹配文本对象（类似 targets.vim）
			selection_modes = {
				["@parameter.outer"] = "v",
				["@function.outer"] = "V",
			},
			include_surrounding_whitespace = false,
		},
		move = {
			set_jumps = true, -- 跳转记录进 jumplist，方便 <C-o>/<C-i> 返回
		},
	},
	config = function(_, opts)
		require("nvim-treesitter-textobjects").setup(opts)

		local select = require("nvim-treesitter-textobjects.select")
		local move = require("nvim-treesitter-textobjects.move")
		local swap = require("nvim-treesitter-textobjects.swap")

		-- 1. 语义文本对象选择（x: 可视模式, o: 操作符等待模式如 daf / cia）
		local select_maps = {
			["af"] = { "@function.outer", "textobjects", "Around function" },
			["if"] = { "@function.inner", "textobjects", "Inside function" },
			["ac"] = { "@class.outer", "textobjects", "Around class" },
			["ic"] = { "@class.inner", "textobjects", "Inside class" },
			["aa"] = { "@parameter.outer", "textobjects", "Around parameter" },
			["ia"] = { "@parameter.inner", "textobjects", "Inside parameter" },
			["al"] = { "@loop.outer", "textobjects", "Around loop" },
			["il"] = { "@loop.inner", "textobjects", "Inside loop" },
			["ai"] = { "@conditional.outer", "textobjects", "Around conditional" },
			["ii"] = { "@conditional.inner", "textobjects", "Inside conditional" },
			["as"] = { "@local.scope", "locals", "Around local scope" },
		}
		for lhs, spec in pairs(select_maps) do
			vim.keymap.set({ "x", "o" }, lhs, function()
				select.select_textobject(spec[1], spec[2])
			end, { desc = "TS: " .. spec[3] })
		end

		-- 2. 语义跳转（避开 Neovim/gitsigns 占用的 [c/]c、[a/]a、[d/]d、[x/]x）
		local move_maps = {
			["]f"] = { move.goto_next_start, "@function.outer", "Next function start" },
			["[f"] = { move.goto_previous_start, "@function.outer", "Prev function start" },
			["]F"] = { move.goto_next_end, "@function.outer", "Next function end" },
			["[F"] = { move.goto_previous_end, "@function.outer", "Prev function end" },
			["]C"] = { move.goto_next_start, "@class.outer", "Next class start" },
			["[C"] = { move.goto_previous_start, "@class.outer", "Prev class start" },
			["]o"] = { move.goto_next_start, "@loop.outer", "Next loop start" },
			["[o"] = { move.goto_previous_start, "@loop.outer", "Prev loop start" },
		}
		for lhs, spec in pairs(move_maps) do
			vim.keymap.set({ "n", "x", "o" }, lhs, function()
				spec[1](spec[2], "textobjects")
			end, { desc = "TS: " .. spec[3] })
		end

		-- 3. 参数交换（挂在 Code 分组下，避免占用 <leader>a 的 Neogen 分组）
		vim.keymap.set("n", "<leader>cn", function()
			swap.swap_next("@parameter.inner")
		end, { desc = "TS: Swap next parameter" })
		vim.keymap.set("n", "<leader>cp", function()
			swap.swap_previous("@parameter.inner")
		end, { desc = "TS: Swap previous parameter" })
	end,
}
