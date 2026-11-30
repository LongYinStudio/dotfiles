return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		-- signs = {
		-- 	add = { text = "+" },
		-- 	change = { text = "~" },
		-- 	delete = { text = "_" },
		-- 	topdelete = { text = "‾" },
		-- 	changedelete = { text = "~" },
		-- 	untracked = { text = "┆" },
		-- },
		-- signs_staged = {
		-- 	add = { text = "+" },
		-- 	change = { text = "~" },
		-- 	delete = { text = "_" },
		-- 	topdelete = { text = "‾" },
		-- 	changedelete = { text = "~" },
		-- },
    signs = {
      add          = { text = '┃' },
      change       = { text = '┃' },
      delete       = { text = '_' },
      topdelete    = { text = '‾' },
      changedelete = { text = '~' },
      untracked    = { text = '┆' },
    },
    signs_staged = {
      add          = { text = '┃' },
      change       = { text = '┃' },
      delete       = { text = '_' },
      topdelete    = { text = '‾' },
      changedelete = { text = '~' },
      untracked    = { text = '┆' },
    },
		signs_staged_enable = true,
		signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
		numhl = false, -- Toggle with `:Gitsigns toggle_numhl`
		linehl = false, -- Toggle with `:Gitsigns toggle_linehl`
		word_diff = false, -- Toggle with `:Gitsigns toggle_word_diff`
		watch_gitdir = {
			enable = true,
			follow_files = true,
		},
		attach_to_untracked = true,
		current_line_blame = true, -- Toggle with `:Gitsigns toggle_current_line_blame`
		current_line_blame_opts = {
			virt_text = true,
			virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
			delay = 1000,
			ignore_whitespace = false,
			use_focus = true,
		},
		current_line_blame_formatter = " <author>, <author_time:%Y-%m-%d> - <summary> ",
		sign_priority = 6,
		update_debounce = 200,
		status_formatter = nil, -- Use default
		max_file_length = 40000,
		preview_config = {
			border = "rounded",
			style = "minimal",
			relative = "cursor",
			row = 0,
			col = 1,
		},
		on_attach = function(bufnr)
			local gs = require("gitsigns")

			local function map(mode, l, r, opts)
				opts = opts or {}
				opts.buffer = bufnr
				vim.keymap.set(mode, l, r, opts)
			end

			-- Navigation
			map("n", "]h", function()
				if vim.wo.diff then
					vim.cmd.normal({ "]c", bang = true })
				else
					gs.nav_hunk("next")
				end
			end, { desc = "Next hunk" })

			map("n", "[h", function()
				if vim.wo.diff then
					vim.cmd.normal({ "[c", bang = true })
				else
					gs.nav_hunk("prev")
				end
			end, { desc = "Previous hunk" })

			map("n", "]H", function()
				gs.nav_hunk("last")
			end, { desc = "Last hunk" })

			map("n", "[H", function()
				gs.nav_hunk("first")
			end, { desc = "First hunk" })

			-- Actions
			map("n", "<leader>gs", gs.stage_hunk, { desc = "Stage/Unstage hunk" })
			map("n", "<leader>gr", gs.reset_hunk, { desc = "Reset hunk" })
			map("v", "<leader>gs", function()
				gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, { desc = "Stage/Unstage hunk" })
			map("v", "<leader>gr", function()
				gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, { desc = "Reset hunk" })

			map("n", "<leader>gp", gs.preview_hunk_inline, { desc = "Preview hunk inline" })
			map("n", "<leader>gP", gs.preview_hunk, { desc = "Preview hunk popup" })
			map("n", "<leader>gS", gs.stage_buffer, { desc = "Stage buffer" })
			map("n", "<leader>gR", gs.reset_buffer, { desc = "Reset buffer" })
			map("n", "<leader>gl", function()
				gs.blame_line({ full = true })
			end, { desc = "Blame line" })
			map("n", "<leader>gB", gs.blame, { desc = "Blame buffer" })
			map("n", "<leader>gd", gs.diffthis, { desc = "Diff this" })
			map("n", "<leader>gD", function()
				gs.diffthis("~")
			end, { desc = "Diff this against parent" })
			map("n", "<leader>gq", gs.setqflist, { desc = "Hunks quickfix/trouble" })

			-- Toggles
			map("n", "<leader>TB", gs.toggle_current_line_blame, { desc = "Toggle blame line" })
			map("n", "<leader>TW", gs.toggle_word_diff, { desc = "Toggle word diff" })

			-- Text object
			map({ "o", "x" }, "ih", gs.select_hunk, { desc = "Select hunk" })
		end,
	},
}
