-- lua/my-im-select/init.lua

local M = {}

-- 默认配置
M.config = {
	-- !! 这里必须修改为你自己 im-select.exe 的实际路径 !!
	im_select_path = "/mnt/d/Tools/im-select.exe", -- 如果已在系统PATH中，则无需写完整路径
	-- 默认模式 (Normal/Visual) 下的输入法 ID
	default_im_id = "1033",
	-- 中文输入法 ID (根据你的实际情况修改)
	chinese_im_id = "2052",
}

-- 用于保存离开 Insert 模式前的输入法状态
local last_insert_im_id = nil
-- 保存进入 Neovim 时的初始输入法
local initial_im_id = nil

-- 获取当前输入法 ID
function M.get_current_im()
	-- 使用 system() 调用外部命令并捕获输出
	-- trim a trailing newline
	local handle = io.popen(M.config.im_select_path)
	if not handle then
		return nil
	end
	local result = handle:read("*a")
	handle:close()

	-- 去除返回值末尾的换行符
	return result:gsub("%s+", "")
end

-- 切换到指定输入法
function M.switch_im(im_id)
	if not im_id then
		return
	end
	local cmd = string.format("%s %s", M.config.im_select_path, im_id)
	-- os.execute(cmd) -- os.execute 会弹窗
	io.popen(cmd) -- 使用 io.popen 来避免命令行窗口闪烁
end

-- 插件初始化函数
function M.setup(opts)
	-- 合并用户配置
	M.config = vim.tbl_deep_extend("force", M.config, opts or {})
	-- 记录初始输入法
	initial_im_id = M.get_current_im()
	-- 初始化时将上次插入模式输入法设置为默认中文输入法
	last_insert_im_id = M.config.chinese_im_id
end

-- 事件处理函数
function M.on_insert_enter()
	M.switch_im(last_insert_im_id)
end

function M.on_insert_leave()
	-- 保存当前(Insert模式下)的输入法状态
	last_insert_im_id = M.get_current_im()
	-- 切换到默认的英文输入法
	M.switch_im(M.config.default_im_id)
end

function M.on_vim_leave()
	-- 退出 nvim 时恢复到初始输入法
	M.switch_im(initial_im_id)
end

return M
