-- ============================================================================
-- 自启动与会话初始化（根据 hyprland.lua 中的 USE_DMS 自动切换桌面组件）
-- ============================================================================

hl.on("hyprland.start", function()
    -- ------------------------------------------------------------------------
    -- 1. 双模式共用基础服务
    -- ------------------------------------------------------------------------
    hl.exec_cmd("/usr/lib/xdg-desktop-portal-hyprland")
    hl.exec_cmd("fcitx5 --replace -d")
    hl.exec_cmd("sleep 5 && safeeyes -e")
    hl.exec_cmd("xrdb ~/.Xresources")

    -- 同步环境变量到 systemd / D-Bus（屏幕共享与桌面门户依赖）
    hl.exec_cmd("systemctl --user import-environment")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XAUTHORITY")

    -- KDE 钱包初始化
    hl.exec_cmd("/usr/lib/pam_kwallet_init")
    hl.exec_cmd("kwalletd6")

    -- ------------------------------------------------------------------------
    -- 2. 按模式启动桌面组件（避免 DMS 与 Waybar/Dunst/SwayOSD/Hypridle/Hyprpaper 冲突）
    -- ------------------------------------------------------------------------
    if USE_DMS then
        hl.exec_cmd("pgrep -x dms >/dev/null || dms run")
    else
        hl.exec_cmd("waybar & nm-applet & dunst & blueman-applet & swayosd-server")
        hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
        hl.exec_cmd("hypridle")
        hl.exec_cmd("hyprpaper")
        hl.exec_cmd("copyq --start-server")
    end
end)

-- ============================================================================
-- 每次重载配置时也会同步执行的 GTK 主题设置
-- ============================================================================
hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme Breeze")
hl.exec_cmd("gsettings set org.gnome.desktop.interface icon-theme Papirus")
hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme breeze_cursors")
hl.exec_cmd("gsettings set org.gnome.desktop.interface text-scaling-factor 1")
hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 24")
