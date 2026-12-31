-- Java & Spring Boot
--
-- nvim-jdtls:
--   Java LSP、Lombok、Java Debug Adapter
--
-- spring-boot.nvim:
--   Spring Boot Language Server、Spring 扩展
--
-- Mason packages:
--   jdtls
--   java-debug-adapter
--   vscode-spring-boot-tools
--
-- Java versions:
--   Java 25: Language Server runtime
--   Java 17/21/25: Project runtimes (mise)

local JAVA_VERSIONS = { "17", "21", "25" }
local LANGUAGE_SERVER_JAVA = "25"

-- ---------------------------------------------------------------------------
-- Paths & Java runtimes
-- ---------------------------------------------------------------------------

local function get_mason_dir()
	return vim.env.MASON or vim.fs.joinpath(vim.fn.stdpath("data"), "mason")
end

local function get_mise_java(version)
	local output = vim.fn.systemlist({
		"mise",
		"where",
		"java@openjdk-" .. version,
	})

	if vim.v.shell_error ~= 0 or not output[1] then
		return nil
	end

	local path = vim.trim(output[1])

	if not vim.uv.fs_stat(path) then
		return nil
	end

	return path
end

local function get_java_executable(version)
	local java_home = get_mise_java(version)

	if not java_home then
		return nil
	end

	local java = vim.fs.joinpath(java_home, "bin", "java")

	return vim.fn.executable(java) == 1 and java or nil
end

local function detect_java_runtimes()
	local runtimes = {}

	for _, version in ipairs(JAVA_VERSIONS) do
		local path = get_mise_java(version)

		if path then
			table.insert(runtimes, {
				name = "JavaSE-" .. version,
				path = path,
			})
		end
	end

	return runtimes
end

-- ---------------------------------------------------------------------------
-- JDTLS extensions
-- ---------------------------------------------------------------------------

local function collect_java_bundles(mason_dir)
	local bundles = {}

	-- Java Debug Adapter
	local debug_jars = vim.fn.globpath(
		vim.fs.joinpath(mason_dir, "share", "java-debug-adapter"),
		"com.microsoft.java.debug.plugin-*.jar",
		true,
		true
	)

	vim.list_extend(bundles, debug_jars)

	-- Spring Boot extensions
	local ok, spring_boot = pcall(require, "spring_boot")

	if ok and type(spring_boot.java_extensions) == "function" then
		vim.list_extend(bundles, spring_boot.java_extensions())
	end

	return bundles
end

-- ---------------------------------------------------------------------------
-- Client command responses
-- ---------------------------------------------------------------------------

local wrapped_exec_command_handler = nil

local function setup_client_commands()
	local method = "workspace/executeClientCommand"
	local handler = vim.lsp.handlers[method]

	-- Neovim >= 0.11 requires every server_request handler to return either a
	-- result or an error. nvim-jdtls forwards the command function's return
	-- value verbatim; Spring Boot's classpath handshake
	-- (vscode-spring-boot.ls.start) returns nil, which rpc.lua rejects with
	-- SERVER_REQUEST_HANDLER_ERROR. Convert nil into an explicit JSON null.
	if handler and handler ~= wrapped_exec_command_handler then
		local base_handler = handler

		wrapped_exec_command_handler = function(err, params, ctx, config)
			local result, response_error = base_handler(err, params, ctx, config)

			if result == nil and response_error == nil then
				return vim.NIL
			end

			return result, response_error
		end

		vim.lsp.handlers[method] = wrapped_exec_command_handler
	end

	-- jdtls sends this VS Code client command after accepting a completion
	-- when signatureHelp is enabled. Without a registered command the request
	-- fails with MethodNotFound, so parameter hints never appear.
	vim.lsp.commands["editor.action.triggerParameterHints"] = function(_, ctx)
		local client = vim.lsp.get_client_by_id(ctx.client_id)

		if client and client.name == "jdtls" then
			vim.lsp.buf.signature_help({ client_id = client.id })
		end

		return true
	end
end

-- ---------------------------------------------------------------------------
-- JDTLS
-- ---------------------------------------------------------------------------

local function attach_jdtls()
	local jdtls = require("jdtls")

	setup_client_commands()

	local mason_dir = get_mason_dir()

	-- Find JDTLS executable
	local jdtls_bin = vim.fs.joinpath(mason_dir, "bin", "jdtls")

	if vim.fn.executable(jdtls_bin) == 0 then
		jdtls_bin = vim.fn.exepath("jdtls")
	end

	if jdtls_bin == "" or vim.fn.executable(jdtls_bin) == 0 then
		vim.notify_once("jdtls 未安装，请运行 :InstallJavaTools", vim.log.levels.WARN)
		return
	end

	-- Project root
	local root_dir = vim.fs.root(0, {
		".git",
		"mvnw",
		"gradlew",
		"pom.xml",
		"build.gradle",
		"build.gradle.kts",
	}) or vim.fn.getcwd()

	-- Isolated workspace for each project
	local project_id = vim.fn.fnamemodify(root_dir, ":p:h:t") .. "-" .. vim.fn.sha256(root_dir):sub(1, 8)

	local workspace_dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", "workspace", project_id)

	-- JDTLS command
	local cmd = { jdtls_bin }

	local java = get_java_executable(LANGUAGE_SERVER_JAVA)

	if java then
		vim.list_extend(cmd, { "--java-executable", java })
	else
		vim.notify("无法定位 Java " .. LANGUAGE_SERVER_JAVA .. "，JDTLS 将使用默认 Java", vim.log.levels.WARN)
	end

	-- Lombok
	local lombok_jar = vim.fs.joinpath(mason_dir, "share", "jdtls", "lombok.jar")

	if not vim.uv.fs_stat(lombok_jar) then
		lombok_jar = vim.fs.joinpath(mason_dir, "packages", "jdtls", "lombok.jar")
	end

	if vim.uv.fs_stat(lombok_jar) then
		table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok_jar)
	end

	vim.list_extend(cmd, { "-data", workspace_dir })

	-- Capabilities
	local capabilities = vim.lsp.protocol.make_client_capabilities()

	local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")

	if ok_cmp then
		capabilities = vim.tbl_deep_extend("force", capabilities, cmp_nvim_lsp.default_capabilities())
	end

	capabilities.textDocument.foldingRange = {
		dynamicRegistration = false,
		lineFoldingOnly = true,
	}

	-- JDTLS configuration
	local config = {
		cmd = cmd,
		root_dir = root_dir,
		capabilities = capabilities,

		init_options = {
			bundles = collect_java_bundles(mason_dir),
		},

		settings = {
			java = {
				eclipse = {
					downloadSources = true,
				},

				maven = {
					downloadSources = true,
				},

				configuration = {
					updateBuildConfiguration = "interactive",
					runtimes = detect_java_runtimes(),
				},

				inlayHints = {
					parameterNames = {
						enabled = "all",
					},
				},

				signatureHelp = {
					enabled = true,
				},

				contentProvider = {
					preferred = "fernflower",
				},
			},
		},

		on_attach = function(_, bufnr)
			-- Debug Adapter
			local debug_dir = vim.fs.joinpath(mason_dir, "share", "java-debug-adapter")

			local debug_jars = vim.fn.globpath(debug_dir, "*.jar", true, true)

			if #debug_jars > 0 then
				pcall(jdtls.setup_dap, {
					hotcodereplace = "auto",
				})

				pcall(require("jdtls.dap").setup_dap_main_class_configs)
			end

			-- Buffer-local keymaps
			local function map(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, {
					buffer = bufnr,
					desc = "Java: " .. desc,
				})
			end

			map("n", "<leader>co", jdtls.organize_imports, "Organize Imports")
			map("n", "<leader>cv", jdtls.extract_variable, "Extract Variable")

			map("x", "<leader>cv", function()
				jdtls.extract_variable(true)
			end, "Extract Variable")

			map("n", "<leader>ck", jdtls.extract_constant, "Extract Constant")

			map("x", "<leader>ck", function()
				jdtls.extract_constant(true)
			end, "Extract Constant")

			map("x", "<leader>cm", function()
				jdtls.extract_method(true)
			end, "Extract Method")
		end,
	}

	jdtls.start_or_attach(config)
end

-- ---------------------------------------------------------------------------
-- Plugin specifications
-- ---------------------------------------------------------------------------

return {
	-- Spring Boot Language Server
	{
		"JavaHello/spring-boot.nvim",
		ft = { "java", "yaml", "jproperties" },

		dependencies = {
			"nvim-telescope/telescope.nvim",
		},

		keys = {
			{
				"<leader>cb",
				"<cmd>SpringBoot<cr>",
				ft = { "java", "yaml", "jproperties" },
				desc = "Spring Boot Picker",
			},
		},

		opts = {
			-- Spring Boot LS requires Java 21+
			java_cmd = get_java_executable(LANGUAGE_SERVER_JAVA) or "java",

			-- Only enable for Spring Boot projects
			project_filter = function(root_dir)
				return require("spring_boot.util").has_spring_boot_dependency(root_dir)
			end,
		},
	},

	-- Java Language Server
	{
		"mfussenegger/nvim-jdtls",
		ft = "java",
		cmd = "InstallJavaTools",

		dependencies = {
			"mfussenegger/nvim-dap",
			"JavaHello/spring-boot.nvim",
			"mason-org/mason.nvim",
		},

		config = function()
			-- Install helper
			vim.api.nvim_create_user_command("InstallJavaTools", function()
				local packages = {
					"jdtls",
					"java-debug-adapter",
					"vscode-spring-boot-tools",
				}

				vim.cmd("MasonInstall " .. table.concat(packages, " "))
			end, {
				desc = "Install Java / Spring Boot Mason packages",
			})

			-- Attach JDTLS
			local group = vim.api.nvim_create_augroup("UserJdtlsAttach", { clear = true })

			vim.api.nvim_create_autocmd("FileType", {
				group = group,
				pattern = "java",
				callback = attach_jdtls,
			})

			-- FileType may have already fired when lazy.nvim loads this plugin
			if vim.bo.filetype == "java" then
				attach_jdtls()
			end
		end,
	},
}
