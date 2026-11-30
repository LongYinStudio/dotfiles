return {
	"mfussenegger/nvim-dap",
	cmd = {
		"DapContinue",
		"DapToggleBreakpoint",
		"DapTerminate",
		"DapShowLog",
		"InstallAllDap",
	},
	keys = {
		{ "<F1>", function() require("dap").continue() end, mode = { "n", "i" }, desc = "Continue" },
		{ "<F2>", function() require("dap").step_over() end, mode = { "n", "i" }, desc = "Step Over" },
		{ "<F3>", function() require("dap").step_into() end, mode = { "n", "i" }, desc = "Step Into" },
		{ "<F4>", function() require("dap").step_out() end, mode = { "n", "i" }, desc = "Step Out" },
		{ "<F5>", function() require("dap").step_back() end, mode = { "n", "i" }, desc = "Step Back" },
		{ "<F6>", function() require("dap").run_last() end, mode = { "n", "i" }, desc = "Run Last" },
		{ "<F7>", function() require("dap").terminate() end, mode = { "n", "i" }, desc = "Terminate" },
		{ "<F8>", function() require("dap").pause() end, mode = { "n", "i" }, desc = "Pause" },
		{ "<F9>", function() require("dap").disconnect() end, mode = { "n", "i" }, desc = "Disconnect" },

		{
			"<leader>dB",
			function()
				require("persistent-breakpoints.api").set_conditional_breakpoint()
			end,
			desc = "Breakpoint Condition",
		},
		{
			"<leader>db",
			function()
				require("persistent-breakpoints.api").toggle_breakpoint()
			end,
			desc = "Toggle Breakpoint",
		},
		{
			"<leader>dD",
			function()
				require("persistent-breakpoints.api").clear_all_breakpoints()
			end,
			desc = "Clear All Breakpoints",
		},
		{ "<leader>dc", function() require("dap").continue() end, desc = "Run/Continue" },
		{
			"<leader>da",
			function()
				local dap = require("dap")
				local function get_args(config)
					local args = type(config.args) == "function" and (config.args() or {}) or config.args or {}
					local args_str = type(args) == "table" and table.concat(args, " ") or args
					config = vim.deepcopy(config)
					config.args = function()
						local new_args = vim.fn.expand(vim.fn.input("Run with args: ", args_str))
						if config.type == "java" then
							return new_args
						end
						return require("dap.utils").splitstr(new_args)
					end
					return config
				end
				dap.continue({ before = get_args })
			end,
			desc = "Run with Args",
		},
		{ "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to Cursor" },
		{ "<leader>dg", function() require("dap").goto_() end, desc = "Go to Line (No Execute)" },
		{ "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
		{ "<leader>dj", function() require("dap").down() end, desc = "Down" },
		{ "<leader>dk", function() require("dap").up() end, desc = "Up" },
		{ "<leader>dl", function() require("dap").run_last() end, desc = "Run Last" },
		{ "<leader>do", function() require("dap").step_out() end, desc = "Step Out" },
		{ "<leader>dO", function() require("dap").step_over() end, desc = "Step Over" },
		{ "<leader>dP", function() require("dap").pause() end, desc = "Pause" },
		{ "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
		{ "<leader>ds", function() require("dap").session() end, desc = "Session" },
		{ "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
		{ "<leader>dw", function() require("dap.ui.widgets").hover() end, desc = "Widgets Hover" },
	},
	init = function()
		vim.fn.sign_define("DapBreakpoint", { text = "🛑", texthl = "", linehl = "", numhl = "" })
		vim.fn.sign_define("DapBreakpointCondition", { text = " ", texthl = "", linehl = "", numhl = "" })
		vim.fn.sign_define("DapLogPoint", { text = " ", texthl = "", linehl = "", numhl = "" })
		vim.fn.sign_define("DapStopped", { text = "👉", texthl = "", linehl = "", numhl = "" })
		vim.fn.sign_define("DapBreakpointRejected", { text = " ", texthl = "", linehl = "", numhl = "" })
	end,
	config = function()
		local dap = require("dap")

		-- 对各个语言的配置
		require("plugins.dap.lang-conf.web")
		require("plugins.dap.lang-conf.codelldb") -- c/c++
		require("plugins.dap.lang-conf.python") -- 使用 mason 安装的 debugpy 或 venv/全局 python

		vim.api.nvim_create_user_command("InstallAllDap", function()
			local packages = { "js-debug-adapter", "codelldb", "debugpy" }
			vim.cmd("MasonInstall " .. table.concat(packages, " "))
		end, {})

		-- 自动开启 UI 与虚拟文本
		dap.listeners.after.event_initialized["dapui_config"] = function()
			require("dapui").open()
			pcall(vim.cmd, "DapVirtualTextEnable")
		end

		local function on_debug_end()
			pcall(vim.cmd, "DapVirtualTextDisable")
			require("persistent-breakpoints.api").store_breakpoints()
		end

		dap.listeners.before.event_terminated["dapui_config"] = on_debug_end
		dap.listeners.before.event_exited["dapui_config"] = on_debug_end
		dap.listeners.before.disconnect["dapui_config"] = on_debug_end

		dap.defaults.fallback.focus_terminal = false
		dap.defaults.fallback.force_external_terminal = false
	end,
}
