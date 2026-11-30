-- Java & Spring Boot 开发支持（nvim-jdtls 接管 jdtls + Lombok + DAP 运行调试，spring-boot.nvim 提供 Spring LS）
-- NOTE: 依赖 Mason 包：jdtls、java-debug-adapter、vscode-spring-boot-tools（可运行 :InstallJavaTools 安装）
local function get_mason_dir()
	return vim.env.MASON or vim.fs.joinpath(vim.fn.stdpath("data"), "mason")
end

local function collect_java_bundles(mason_dir)
	local bundles = {}

	-- 1. java-debug-adapter（运行与断点调试主类）
	local debug_jars = vim.fn.globpath(
		vim.fs.joinpath(mason_dir, "share", "java-debug-adapter"),
		"com.microsoft.java.debug.plugin-*.jar",
		true,
		true
	)
	vim.list_extend(bundles, debug_jars)

	-- 2. spring-boot.nvim 提供的 jdtls 扩展 jar（依赖提示 / Code Action 等）
	local ok_boot, spring_boot = pcall(require, "spring_boot")
	if ok_boot and type(spring_boot.java_extensions) == "function" then
		vim.list_extend(bundles, spring_boot.java_extensions())
	end

	return bundles
end

local function detect_java_runtimes()
	local candidates = {
		{ name = "JavaSE-17", path = "/usr/lib/jvm/java-17-openjdk" },
		{ name = "JavaSE-21", path = "/usr/lib/jvm/java-21-openjdk" },
		{ name = "JavaSE-25", path = "/usr/lib/jvm/java-25-openjdk" },
	}
	local runtimes = {}
	for _, rt in ipairs(candidates) do
		if vim.uv.fs_stat(rt.path) then
			table.insert(runtimes, rt)
		end
	end
	return runtimes
end

return {
	{
		"JavaHello/spring-boot.nvim",
		ft = { "java", "yaml", "jproperties" },
		dependencies = { "nvim-telescope/telescope.nvim" },
		keys = {
			{
				"<leader>cb",
				"<cmd>SpringBoot<cr>",
				ft = { "java", "yaml", "jproperties" },
				desc = "Spring Boot Picker",
			},
		},
		opts = {
			-- 仅在 pom.xml / build.gradle 含 Spring Boot 依赖的工程中启动，避免普通 Java/YAML 误触发
			project_filter = function(root_dir)
				return require("spring_boot.util").has_spring_boot_dependency(root_dir)
			end,
		},
	},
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
			vim.api.nvim_create_user_command("InstallJavaTools", function()
				local pkgs = { "jdtls", "java-debug-adapter", "vscode-spring-boot-tools" }
				vim.cmd("MasonInstall " .. table.concat(pkgs, " "))
			end, { desc = "Install Java / Spring Boot Mason packages" })

			local function attach_jdtls()
				local jdtls = require("jdtls")
				local mason_dir = get_mason_dir()
				local jdtls_bin = vim.fs.joinpath(mason_dir, "bin", "jdtls")
				if vim.fn.executable(jdtls_bin) == 0 then
					jdtls_bin = vim.fn.exepath("jdtls")
				end
				if jdtls_bin == "" or vim.fn.executable(jdtls_bin) == 0 then
					vim.notify_once(
						"jdtls 未安装：请运行 :InstallJavaTools（或 :MasonInstall jdtls）",
						vim.log.levels.WARN
					)
					return
				end

				local root_dir = vim.fs.root(0, { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle", "build.gradle.kts" })
					or vim.fn.getcwd()
				local project_id = vim.fn.fnamemodify(root_dir, ":p:h:t")
					.. "-"
					.. vim.fn.sha256(root_dir):sub(1, 8)
				local workspace_dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", "workspace", project_id)

				local cmd = { jdtls_bin }
				-- Mason 的最新版 jdtls（v1.63+）需要 JavaSE 25 启动自身容器，而系统默认 java 为 21；
				-- 这里仅指定运行 jdtls 服务端自身的 JDK 25，项目编译/运行版本仍由下方 settings.java.configuration.runtimes 决定。
				local jdtls_java = "/usr/lib/jvm/java-25-openjdk/bin/java"
				if vim.fn.executable(jdtls_java) == 1 then
					vim.list_extend(cmd, { "--java-executable", jdtls_java })
				end
				local lombok_jar = vim.fs.joinpath(mason_dir, "share", "jdtls", "lombok.jar")
				if not vim.uv.fs_stat(lombok_jar) then
					lombok_jar = vim.fs.joinpath(mason_dir, "packages", "jdtls", "lombok.jar")
				end
				if vim.uv.fs_stat(lombok_jar) then
					table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok_jar)
				end
				vim.list_extend(cmd, { "-data", workspace_dir })

				local capabilities = vim.lsp.protocol.make_client_capabilities()
				local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
				if ok_cmp then
					capabilities = vim.tbl_deep_extend("force", capabilities, cmp_nvim_lsp.default_capabilities())
				end
				capabilities.textDocument.foldingRange = {
					dynamicRegistration = false,
					lineFoldingOnly = true,
				}

				local bundles = collect_java_bundles(mason_dir)

				local config = {
					cmd = cmd,
					root_dir = root_dir,
					capabilities = capabilities,
					init_options = {
						bundles = bundles,
					},
					settings = {
						java = {
							eclipse = { downloadSources = true },
							maven = { downloadSources = true },
							configuration = {
								updateBuildConfiguration = "interactive",
								runtimes = detect_java_runtimes(),
							},
							inlayHints = {
								parameterNames = { enabled = "all" },
							},
							signatureHelp = { enabled = true },
							contentProvider = { preferred = "fernflower" },
						},
					},
					on_attach = function(_, bufnr)
						-- 若已安装 java-debug-adapter，自动挂接 nvim-dap 与主类发现
						if #vim.fn.globpath(vim.fs.joinpath(mason_dir, "share", "java-debug-adapter"), "*.jar", true, true) > 0 then
							pcall(jdtls.setup_dap, { hotcodereplace = "auto" })
							pcall(require("jdtls.dap").setup_dap_main_class_configs)
						end

						local map = function(mode, lhs, rhs, desc)
							vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = "Java: " .. desc })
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

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("UserJdtlsAttach", { clear = true }),
				pattern = "java",
				callback = attach_jdtls,
			})

			-- 首次由 ft = "java" 触发加载时，当前 buffer 的 FileType 已发出，需手动补跑一次
			if vim.bo.filetype == "java" then
				attach_jdtls()
			end
		end,
	},
}
