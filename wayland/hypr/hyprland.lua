-- ============================================================================
-- Hyprland 主配置文件 (适配 Hyprland 0.55+ / 0.57.2 Lua 配置系统)
-- 文档参考: https://wiki.hypr.land/configuring/
-- ============================================================================

-- 【桌面模式切换开关】
--   true  = 使用 DMS (DankMaterialShell 一体化桌面，屏蔽 Waybar/Wofi/Dunst/SwayOSD/Hypridle/Hyprpaper/CopyQ 避免冲突)
--   false = 使用传统套件 (Waybar + Wofi + Dunst + SwayOSD + Hypridle + Hyprpaper + CopyQ)
USE_DMS = true

-- 基础模块（双模式共用）
require("lib.env")
require("lib.monitors")
require("lib.variables")
require("lib.window_rules")
require("lib.keybinds")
require("lib.autostart")

-- DMS 专属模块（仅在 USE_DMS = true 时加载）
if USE_DMS then
    require("dms.windowrules")
    require("dms.binds")
    require("dms.binds-user")
    require("dms.cursor")
end
