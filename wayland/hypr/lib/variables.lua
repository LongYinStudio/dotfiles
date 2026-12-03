-- ============================================================================
-- 核心外观、输入、动画与布局配置
-- 文档参考: https://wiki.hypr.land/configuring/core/config-options/
-- ============================================================================

hl.config({
    -- 输入设备配置
    input = {
        kb_layout = "us",
        -- Copilot 按键默认映射为 Meta(Super)+Shift+F23
        kb_options = "fkeys:basic_13-24",
        numlock_by_default = false,
        follow_mouse = 0,
        mouse_refocus = true,
        float_switch_override_focus = 0,
        sensitivity = 0.0,

        touchpad = {
            natural_scroll = true,
            scroll_factor = 1.0,
        },
    },

    -- 通用窗口与边框配置
    general = {
        gaps_in = 3,
        gaps_out = 6,
        border_size = 3,
        col = {
            active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        layout = "dwindle",
        resize_on_border = true,
    },

    -- 光标行为
    cursor = {
        hide_on_key_press = true,
    },

    -- 窗口装饰（圆角、阴影、模糊）
    decoration = {
        rounding = 3,
        -- active_opacity = 0.9,
        -- inactive_opacity = 0.8,
        -- fullscreen_opacity = 0.9,

        shadow = {
            enabled = true,
        },

        blur = {
            enabled = false,
            size = 3,
            passes = 1,
            new_optimizations = true,
        },
    },

    -- 动画总开关
    animations = {
        enabled = true,
    },

    -- Dwindle 布局参数（注：dwindle.pseudotile 已在 Hyprland 0.55+ 移除）
    dwindle = {
        force_split = 2,
        preserve_split = true,
    },

    -- Master 布局参数（备用）
    master = {
        new_status = "master",
    },

    -- 杂项设置
    misc = {
        disable_hyprland_logo = false,
        -- 允许在锁屏应用崩溃（红屏）后重新拉起锁屏进程
        allow_session_lock_restore = true,
    },

    -- XWayland 缩放设置：禁用 Hyprland 对 XWayland 窗口的强行拉伸缩放（避免高分屏下发虚或二次放大）
    xwayland = {
        force_zero_scaling = true,
    },
})

-- ============================================================================
-- 动画曲线与动效定义
-- ============================================================================
hl.curve("myBezier",  { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("myBezier1", { type = "bezier", points = { { 0.25, 0.9 }, { 0.1, 1.0 } } })

hl.animation({ leaf = "windows",          enabled = true, speed = 7,  bezier = "myBezier1" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 7,  bezier = "default", style = "popin 40%" })
hl.animation({ leaf = "border",           enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle",      enabled = true, speed = 8,  bezier = "default" })
hl.animation({ leaf = "fade",             enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 6,  bezier = "default" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 6,  bezier = "default", style = "fade" }) -- 可选 slide / slidevert

-- ============================================================================
-- 触控板手势（Hyprland 0.53+ 新手势 API）
-- ============================================================================
-- Fingers: Desktop Zoom
hl.gesture({
    fingers = 2,
    direction = "pinch",
    action = "cursor_zoom",
    zoom_level = 1,
    mode = "live",
})
-- 左右滑动：切换工作区（1:1 动画）
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
    scale = 1.2,
})
-- 向上：全屏当前窗口
hl.gesture({
    fingers = 3,
    direction = "up",
    action = "fullscreen",
})
-- 向下：最大化当前窗口
hl.gesture({
    fingers = 3,
    direction = "down",
    action = "fullscreen",
    mode = "maximize",
})
-- 捏合：强制浮动
hl.gesture({
    fingers = 3,
    direction = "pinchin",
    action = "float",
    mode = "float",
})
-- 张开：恢复平铺
hl.gesture({
    fingers = 3,
    direction = "pinchout",
    action = "float",
    mode = "tile",
})
-- 左右滑动：移动当前窗口
hl.gesture({
    fingers = 4,
    direction = "horizontal",
    action = "move",
})
-- 上下滑动：切换 Scratchpad 特殊工作区
hl.gesture({
    fingers = 4,
    direction = "vertical",
    action = "special",
    workspace_name = "scratchpad",
})
-- 捏合：调整窗口大小
hl.gesture({
    fingers = 4,
    direction = "pinch",
    action = "resize",
})
