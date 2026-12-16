local function dial(increment, g)
	local mode = vim.fn.mode(true)
	local is_visual = mode == "v" or mode == "V" or mode == "\22"
	local func = (increment and "inc" or "dec") .. (g and "_g" or "_") .. (is_visual and "visual" or "normal")
	local group = vim.bo.ft == "lua" and "lua" or "default"
	return require("dial.map")[func](group)
end

---@type LazySpec
return {
	"monaqa/dial.nvim",
	keys = {
		{
			"<C-a>",
			function()
				return dial(true)
			end,
			expr = true,
			desc = "Increment",
			mode = { "n", "x" },
		},
		{
			"<C-x>",
			function()
				return dial(false)
			end,
			expr = true,
			desc = "Decrement",
			mode = { "n", "x" },
		},
		{
			"g<C-a>",
			function()
				return dial(true, true)
			end,
			expr = true,
			desc = "Increment (g)",
			mode = { "n", "x" },
		},
		{
			"g<C-x>",
			function()
				return dial(false, true)
			end,
			expr = true,
			desc = "Decrement (g)",
			mode = { "n", "x" },
		},
	},
	config = function()
		local augend = require("dial.augend")
		local config = require("dial.config")

		local default = {
			augend.integer.alias.decimal,
			augend.constant.alias.bool, -- boolean value (true <-> false)
			augend.constant.alias.alpha,
			augend.constant.alias.Alpha,
			augend.date.alias["%Y/%m/%d"], -- date (2022/02/19, etc.)
			augend.integer.alias.hex, -- nonnegative hex number  (0x01, 0x1a1f, etc.)
			augend.integer.new({
				radix = 16,
				prefix = "0x",
				natural = true,
				case = "upper",
			}),
			augend.constant.new({
				elements = { "and", "or" },
				word = true, -- if false, "sand" is incremented into "sor", "doctor" into "doctand", etc.
				cyclic = true, -- "or" is incremented into "and".
			}),
			augend.constant.new({
				elements = { "True", "False" },
				word = true, -- 匹配一个单词
				cyclic = true, -- "or" is incremented into "and".
			}),
			augend.constant.new({
				elements = { "+", "-" },
				word = false, -- 匹配一个单词
				cyclic = true, -- "or" is incremented into "and".
			}),
			augend.constant.new({
				elements = { "<", ">" },
				word = false, -- 匹配一个单词
				cyclic = true, -- "or" is incremented into "and".
			}),
			augend.constant.new({
				elements = { "&&", "||" },
				word = false,
				cyclic = true,
			}),
			augend.constant.new({
				elements = { "++", "--" },
				word = false,
				cyclic = true,
			}),
			augend.constant.new({
				elements = { "!==", "===" },
				word = false,
				cyclic = true,
			}),
			augend.constant.new({
				elements = { "MAX", "MIN" },
				word = true,
				cyclic = true,
			}),
			augend.constant.new({
				elements = { "max", "min" },
				word = true,
				cyclic = true,
			}),
			augend.constant.new({
				elements = {
					"January",
					"February",
					"March",
					"April",
					"May",
					"June",
					"July",
					"August",
					"September",
					"October",
					"November",
					"December",
				},
				word = true,
				cyclic = true,
			}),
			augend.constant.new({
				elements = {
					"Monday",
					"Tuesday",
					"Wednesday",
					"Thursday",
					"Friday",
					"Saturday",
					"Sunday",
				},
				word = true,
				cyclic = true,
			}),
			augend.constant.new({
				elements = {
					"Mon",
					"Tue",
					"Wed",
					"Thu",
					"Fri",
					"Sat",
					"Sun",
				},
				word = true,
				cyclic = true,
			}),
			augend.constant.new({
				elements = {
					"error",
					"warn",
					"info",
					"debug",
					"trace",
				},
				word = true,
				cyclic = true,
			}),
			augend.constant.new({
				elements = {
					"first",
					"second",
					"third",
					"fourth",
					"fifth",
					"sixth",
					"seventh",
					"eighth",
					"ninth",
					"tenth",
				},
				word = true,
				cyclic = true,
			}),
			augend.constant.new({
				elements = {
					"zero",
					"one",
					"two",
					"three",
					"four",
					"five",
					"six",
					"seven",
					"eight",
					"nine",
					"ten",
				},
				word = true,
				cyclic = true,
			}),
			augend.hexcolor.new({
				case = "lower",
			}),
			augend.constant.new({
				elements = { "left", "right" },
				word = true,
				cyclic = true,
			}),
			augend.constant.new({
				elements = { "up", "down" },
				word = true,
				cyclic = true,
			}),
			augend.constant.new({
				elements = {
					"FIX",
					"TODO",
					"HACK",
					"WARN",
					"PERF",
					"NOTE",
					"TEST",
					"SAFETY",
				},
				word = true,
				cyclic = true,
			}),
		}

		local other = vim.deepcopy(default)
		table.insert(
			other,
			augend.constant.new({
				elements = { "==", "!=" },
				word = false,
				cyclic = true,
			})
		)

    local lua = vim.deepcopy(default)
		table.insert(
			lua,
			augend.constant.new({
				elements = { "==", "~=" },
				word = false,
				cyclic = true,
			})
		)

		config.augends:register_group({
			default = other,
			lua = lua,
		})
	end,
}
