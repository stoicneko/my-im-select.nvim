-- plugin/my-im-select.lua

-- 防止重复加载
if vim.g.my_im_select_loaded then
	return
end
vim.g.my_im_select_loaded = 1

local im_select = require("my-im-select")

-- 创建一个自动命令组，方便管理
local im_augroup = vim.api.nvim_create_augroup("MyIMSelect", { clear = true })

-- 进入插入模式时
vim.api.nvim_create_autocmd("InsertEnter", {
	group = im_augroup,
	pattern = "*",
	callback = function()
		im_select.on_insert_enter()
	end,
})

-- 离开插入模式时
vim.api.nvim_create_autocmd("InsertLeave", {
	group = im_augroup,
	pattern = "*",
	callback = function()
		im_select.on_insert_leave()
	end,
})

-- 从 Visual 模式回到 Normal 模式时 (v:mode 在 Normal 模式下是 'n')
-- 这确保了在 Visual 模式选择后按 Esc 也能切回英文
vim.api.nvim_create_autocmd("ModeChanged", {
	group = im_augroup,
	pattern = "[vV\x16]:n", -- v, V, Ctrl-V (blockwise) to n
	callback = function()
		im_select.switch_im(im_select.config.default_im_id)
	end,
})

-- 退出 Neovim 前
vim.api.nvim_create_autocmd("VimLeavePre", {
	group = im_augroup,
	pattern = "*",
	callback = function()
		im_select.on_vim_leave()
	end,
})
