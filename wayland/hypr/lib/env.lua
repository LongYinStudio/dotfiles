-- ============================================================================
-- 环境变量配置
-- 文档参考: https://wiki.hypr.land/configuring/core/environment-variables/
-- ============================================================================

-- 基础语言与光标大小
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("LANG", "zh_CN.UTF-8")
hl.env("LANGUAGE", "zh_CN:en_US")
hl.env("LC_CTYPE", "en_US.UTF-8")

-- Wayland / XDG 会话标识
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_MENU_PREFIX", "plasma-")

-- fcitx5 输入法（Wayland 原生应用建议不设 GTK_IM_MODULE，避免输入法弹窗异常）
-- hl.env("GTK_IM_MODULE", "fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")

-- ============================================================================
-- 显卡与硬件加速（按当前硬件取消注释对应配置）
-- ============================================================================

-- Intel 核显（Skylake 及更新 CPU 推荐 iHD）
hl.env("LIBVA_DRIVER_NAME", "iHD")
hl.env("GBM_BACKEND", "drm")

-- AMD 显卡备用:
-- hl.env("LIBVA_DRIVER_NAME", "radeonsi")
-- hl.env("AMD_VULKAN_ICD", "RADV")

-- NVIDIA 显卡备用:
-- hl.env("LIBVA_DRIVER_NAME", "nvidia")
-- hl.env("GBM_BACKEND", "nvidia-drm")
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
-- hl.env("NVD_BACKEND", "direct")

-- Electron / Chromium 原生 Wayland（解决高分屏分数缩放下 QQ 等应用发虚或缩放异常）
-- hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("XFT_DPI", "153")

-- 通用兼容选项（仅在遇到特定问题时取消注释）:
-- hl.env("WLR_DRM_NO_ATOMIC", "1")
