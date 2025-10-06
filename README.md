# my-im-select.nvim

一个在 Windows/Wsl 环境下为 Neovim 自动切换输入法的插件。

## 功能

-   在 Normal/Visual 模式下自动切换为英文输入法。
-   进入 Insert 模式时，恢复上次在该模式下使用的输入法（状态记忆）。

## 安装 (lazy.nvim)

```lua
{
  "你的GitHub用户名/my-im-select.nvim",
  event = "VeryLazy",
  opts = {
    im_select_path = "/mnt/c/path/to/your/im-select.exe",
    default_im_id = "1033",
    chinese_im_id = "2052",
  },
  config = function(_, opts)
    require("my-im-select").setup(opts)
  end,
}
