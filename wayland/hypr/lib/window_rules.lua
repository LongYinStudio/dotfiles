-- ============================================================================
-- 工作区与窗口规则 (适配 Hyprland 0.53+ / 0.57.2 Lua API)
-- 获取窗口信息: hyprctl clients
-- 文档参考: https://wiki.hypr.land/configuring/core/rules/
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 工作区智能无间隙（仅单平铺窗口或最大化时隐藏间隙与边框）
-- ----------------------------------------------------------------------------
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })

hl.window_rule({
    name        = "no-gaps-wtv1",
    match       = { float = false, workspace = "w[tv1]" },
    border_size = 0,
    rounding    = 0,
})

hl.window_rule({
    name        = "no-gaps-f1",
    match       = { float = false, workspace = "f[1]" },
    border_size = 0,
    rounding    = 0,
})

-- 默认所有窗口圆角
hl.window_rule({
    name     = "global-rounding",
    match    = { class = ".*" },
    rounding = 10,
})

-- ----------------------------------------------------------------------------
-- 通用系统弹窗、认证代理、图片查看与压缩工具
-- ----------------------------------------------------------------------------
hl.window_rule({
    name  = "float-system-utilities",
    match = { class = "^(.*polkit-kde.*|.*polkit-gnome.*|engrampa|Display|Viewnior|lua5.1|XnViewMP|uTools)$" },
    float = true,
})

hl.window_rule({
    name  = "float-system-titles",
    match = { title = "^(微信|wdisplays)$" },
    float = true,
})

hl.window_rule({
    name  = "tile-neovide",
    match = { class = "^neovide$" },
    tile  = true,
})

-- ----------------------------------------------------------------------------
-- 即时通讯与会议软件
-- ----------------------------------------------------------------------------
hl.window_rule({
    name   = "float-qq",
    match  = { class = "^QQ$" },
    float  = true,
    size   = "55% 70%",
    center = true,
})

hl.window_rule({
    name  = "float-wemeet",
    match = { class = "^wemeetapp$" },
    float = true,
})

-- ----------------------------------------------------------------------------
-- 歌词、翻译、剪贴板与代理工具
-- ----------------------------------------------------------------------------
hl.window_rule({
    name  = "waylyrics",
    match = { class = "^io\\.github\\.waylyrics\\.Waylyrics$" },
    float = true,
    size  = "70% 17%",
    move  = "15% 820",
})

hl.window_rule({
    name  = "pot-translator",
    match = {
        class = "^(pot)$",
        title = "(Translator|OCR|PopClip|Translate|Recognize)",
    },
    float = true,
    move  = "cursor_x cursor_y",
})

hl.window_rule({
    name   = "copyq-and-clash-verge",
    match  = { class = "^(com\\.github\\.hluk\\.copyq|clash-verge|zenity)$" },
    float  = true,
    size   = "45% 60%",
    center = true,
})

-- ----------------------------------------------------------------------------
-- 桌面组件、启动器与截图标注
-- ----------------------------------------------------------------------------
hl.window_rule({
    name    = "ags-and-settings",
    match   = { class = "^(com\\.github\\.Aylur\\.ags|ags|Settings)$" },
    float   = true,
    no_anim = true,
})

hl.window_rule({
    name        = "rofi",
    match       = { class = "^Rofi$" },
    float       = true,
    border_size = 1,
})

-- wofi 开启 normal_window=true 后作为普通浮动窗口居中置顶显示，去掉 Hyprland 自带边框
hl.window_rule({
    name        = "wofi",
    match       = { class = "^wofi$" },
    float       = true,
    center      = true,
    pin         = true,
    no_anim     = true,
    border_size = 0,
    no_shadow   = true,
})

hl.window_rule({
    match  = { class = "com.gabm.satty" },
    float  = true,
    center = true,
    pin    = true,
    size   = { 1000, 800 },
})

hl.window_rule({
    name              = "flameshot-overlay",
    match             = { class = "^flameshot$" },
    float             = true,
    fullscreen        = true,
    pin               = true,
    no_anim           = true,
    opaque            = true,
    keep_aspect_ratio = true,
    border_size       = 0,
    no_shadow         = true,
})

-- ----------------------------------------------------------------------------
-- 常用浮动居中应用（文件管理器、编辑器、看图、系统控制等）
-- ----------------------------------------------------------------------------
hl.window_rule({
    name   = "float-file-managers-and-graphviz",
    match  = { class = "^(thunar|dolphin|Graphviz)$" },
    float  = true,
    size   = "50% 80%",
    center = true,
})

hl.window_rule({
    name   = "float-file-picker",
    match  = { class = "xdg-desktop-portal-gtk" },
    float  = true,
    size   = "50% 80%",
    center = true,
})

hl.window_rule({
    name   = "float-kate",
    match  = { class = "^org\\.kde\\.kate$" },
    float  = true,
    size   = "50% 70%",
    center = true,
})

hl.window_rule({
    name   = "float-kcalc",
    match  = { class = "^org\\.kde\\.kcalc$" },
    float  = true,
    size   = "50% 70%",
    center = true,
})

hl.window_rule({
    name   = "float-image-and-sysmon",
    match  = { class = "^(org\\.kde\\.gwenview|.*nomacs.*|org\\.kde\\.plasma-systemmonitor)$" },
    float  = true,
    size   = "60% 60%",
    center = true,
})

hl.window_rule({
    name   = "float-pavucontrol",
    match  = { class = "^pavucontrol$" },
    float  = true,
    size   = "60% 50%",
    center = true,
})

hl.window_rule({
    name   = "float-blueman",
    match  = { class = "^blueman-manager$" },
    float  = true,
    size   = "50% 45%",
    center = true,
})

hl.window_rule({
    name     = "float-nm-connection-editor",
    match    = { class = "^nm-connection-editor$" },
    float    = true,
    rounding = 10,
})

hl.window_rule({
    name     = "float-gnome-calendar",
    match    = { class = "^org\\.gnome\\.Calendar$" },
    float    = true,
    rounding = 20,
    size     = "30% 40%",
    -- 左右各留 35%，横向居中显示
    move     = "35% 55",
})

-- ----------------------------------------------------------------------------
-- 调试与开发工具
-- ----------------------------------------------------------------------------
hl.window_rule({
    name  = "float-jitwatch-class",
    match = { class = ".*jitwatch.*" },
    float = true,
})

hl.window_rule({
    name  = "float-jitwatch-title",
    match = { title = ".*JITWatch.*" },
    float = true,
})

-- ----------------------------------------------------------------------------
-- 按键显示工具 screenkey（无焦点悬浮在指定显示器右下角）
-- ----------------------------------------------------------------------------
hl.window_rule({
    name             = "screenkey",
    match            = { class = "^(screenkey)$", title = "^(screenkey)$" },
    float            = true,
    move             = "72% 87%",
    size             = "26% 12%",
    monitor          = 1,
    opaque           = true,
    no_focus         = true,
    no_initial_focus = true,
})
