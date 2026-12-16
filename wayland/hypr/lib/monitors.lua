-- ============================================================================
-- 显示器配置
-- 文档参考: https://wiki.hypr.land/configuring/core/monitors/
-- 查看当前显示器名称与支持模式: hyprctl monitors all
-- ============================================================================

-- 笔记本内屏
hl.monitor({
    output    = "eDP-1",
    -- mode      = "1920x1200@60",
    mode      = "3072x1920@120",
    position  = "0x0",
    scale     = 1.6,
    transform = 0,
})

-- 外接 HDMI 显示器（默认作为 eDP-1 右侧扩展屏；若需镜像屏请取消 mirror 注释）
hl.monitor({
    output    = "HDMI-A-1",
    mode      = "1920x1080@60",
    position  = "auto-right",
    -- mirror    = "eDP-1",
    scale     = 1,
    transform = 0,
})

-- 兜底规则：未显式配置的其它外接显示器自动使用首选分辨率与缩放
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
