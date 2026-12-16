-- ASCII 绘图插件 (绘制流程图、方框、连线等)
local function toggle_venn()
	if not vim.b.venn_enabled then
		vim.b.venn_enabled = true
		vim.b.venn_prev_ve = vim.wo.virtualedit
		vim.wo.virtualedit = "all"

		-- 使用 H/J/K/L 绘制线条
		vim.keymap.set("n", "J", "<C-v>j:VBox<CR>", { buffer = 0, silent = true, desc = "Venn draw down" })
		vim.keymap.set("n", "K", "<C-v>k:VBox<CR>", { buffer = 0, silent = true, desc = "Venn draw up" })
		vim.keymap.set("n", "L", "<C-v>l:VBox<CR>", { buffer = 0, silent = true, desc = "Venn draw right" })
		vim.keymap.set("n", "H", "<C-v>h:VBox<CR>", { buffer = 0, silent = true, desc = "Venn draw left" })
		-- 可视模式下按 f 绘制方框
		vim.keymap.set("v", "f", ":VBox<CR>", { buffer = 0, silent = true, desc = "Venn draw box" })

		vim.notify("Venn mode enabled (H/J/K/L: line, v+f: box)", vim.log.levels.INFO)
	else
		vim.wo.virtualedit = vim.b.venn_prev_ve or ""
		vim.b.venn_prev_ve = nil
		vim.b.venn_enabled = nil

		for _, key in ipairs({ "J", "K", "L", "H" }) do
			pcall(vim.keymap.del, "n", key, { buffer = 0 })
		end
		pcall(vim.keymap.del, "v", "f", { buffer = 0 })

		vim.notify("Venn mode disabled", vim.log.levels.INFO)
	end
end

return {
	"jbyuki/venn.nvim",
	enabled = false,
	cmd = { "VBox", "VBoxD", "VBoxH", "VBoxO", "VBoxDO", "VBoxHO", "VFill", "HFill" },
	keys = {
		{ "<leader>v", toggle_venn, desc = "Toggle Venn (ASCII Draw)" },
	},
}
