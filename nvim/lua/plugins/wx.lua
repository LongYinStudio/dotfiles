return {
	"chemzqm/wxapp.vim",
	ft = { "wxml", "wxss", "wxs" },
	cmd = "Wxgen",
	init = function()
		-- 懒加载期间插件自带 ftdetect 尚未进 rtp，需预先注册扩展名映射以正确触发 ft 加载
		vim.filetype.add({
			extension = {
				wxml = "wxml",
				wxss = "wxss",
				wxs = "wxs",
			},
		})
	end,
}
