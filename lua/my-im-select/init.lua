-- lua/my-im-select/init.lua

local M = {}

-- 默认配置
M.config = {
	im_select_path = "/mnt/d/Tools/im-select.exe",
	default_im_id = "1033",
	chinese_im_id = "2052",
}

-- 用于保存离开 Insert 模式前的输入法状态
local last_insert_im_id = nil
-- 保存进入 Neovim 时的初始输入法
local initial_im_id = nil

-- 异步获取当前输入法 ID，通过回调返回结果
---@param callback fun(im_id: string|nil)
function M.get_current_im_async(callback)
	vim.system({ M.config.im_select_path }, { text = true }, function(obj)
		if obj.code ~= 0 then
			callback(nil)
			return
		end
		local result = (obj.stdout or ""):gsub("%s+", "")
		callback(result)
	end)
end

-- 同步获取当前输入法 ID（仅用于初始化等必须同步的场景）
-- 带超时保护，避免无限阻塞
---@param timeout_ms? number 超时时间（毫秒），默认 2000
---@return string|nil
function M.get_current_im(timeout_ms)
	local result = vim.system({ M.config.im_select_path }, { text = true }):wait(timeout_ms or 2000)
	if result.code ~= 0 then
		return nil
	end
	return (result.stdout or ""):gsub("%s+", "")
end

-- 异步切换到指定输入法（不阻塞编辑器）
function M.switch_im_async(im_id)
	if not im_id then
		return
	end
	vim.system({ M.config.im_select_path, im_id })
end

-- 同步切换输入法（带超时保护，仅用于 VimLeavePre 等必须等待的场景）
---@param im_id string|nil
---@param timeout_ms? number 超时时间（毫秒），默认 2000
function M.switch_im(im_id, timeout_ms)
	if not im_id then
		return
	end
	vim.system({ M.config.im_select_path, im_id }):wait(timeout_ms or 2000)
end

-- 插件初始化函数
function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", M.config, opts or {})
	-- 异步记录初始输入法，不阻塞启动
	M.get_current_im_async(function(im_id)
		initial_im_id = im_id
	end)
	last_insert_im_id = M.config.chinese_im_id
end

-- 事件处理函数
function M.on_insert_enter()
	M.switch_im_async(last_insert_im_id)
end

function M.on_insert_leave()
	-- 异步获取当前输入法后切换到英文
	M.get_current_im_async(function(im_id)
		last_insert_im_id = im_id
		M.switch_im_async(M.config.default_im_id)
	end)
end

function M.on_vim_leave()
	-- 退出时用同步调用（带超时），确保输入法恢复
	M.switch_im(initial_im_id, 1000)
end

return M
