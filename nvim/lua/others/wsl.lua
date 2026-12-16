if vim.fn.has("wsl") == 1 then
	local clip = "/mnt/c/Windows/System32/clip.exe"
	if vim.fn.executable(clip) == 1 then
		vim.api.nvim_create_autocmd("TextYankPost", {
			group = vim.api.nvim_create_augroup("WSLYank", { clear = true }),
			callback = function()
				local text = table.concat(vim.v.event.regcontents or {}, "\r")
				vim.fn.system(clip, text)
			end,
		})
	end
end
