-- ============================================================================
-- 快捷键与子映射配置 (适配 Hyprland 0.55+ / 0.57.2 Lua API)
-- 文档参考: https://wiki.hypr.land/configuring/core/binds/
-- ============================================================================

local mainMod  = "SUPER"
local shiftMod = "SUPER + SHIFT"
local altMod   = "SUPER + ALT"
local alt      = "ALT"

hl.bind(shiftMod .. " + R",      hl.dsp.exec_cmd("hyprctl reload && dms notify 'Hyprland Reloaded'"))

-- ============================================================================
-- 窗口焦点、移动与基础操作
-- ============================================================================

-- Vim 风格方向键切换焦点
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }))

-- 移动窗口位置
hl.bind(shiftMod .. " + h", hl.dsp.window.move({ direction = "left" }))
hl.bind(shiftMod .. " + l", hl.dsp.window.move({ direction = "right" }))
hl.bind(shiftMod .. " + k", hl.dsp.window.move({ direction = "up" }))
hl.bind(shiftMod .. " + j", hl.dsp.window.move({ direction = "down" }))

-- 窗口状态切换
hl.bind(mainMod .. " + f",      hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(shiftMod .. " + q",     hl.dsp.window.close())
-- hl.bind(shiftMod .. " + e",     hl.dsp.exit())
hl.bind(shiftMod .. " + space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P",      hl.dsp.window.pseudo())
-- 注：Hyprland 0.54+ 已移除旧 togglesplit dispatcher，改用 hl.dsp.layout("togglesplit")
hl.bind(mainMod .. " + s",      hl.dsp.layout("togglesplit"))
hl.bind(shiftMod .. " + c",     hl.dsp.window.center())

-- Dwindle 布局：预选下一个新窗口的分割方向
hl.bind("CTRL + SUPER + h", hl.dsp.layout("preselect l"))
hl.bind("CTRL + SUPER + l", hl.dsp.layout("preselect r"))
hl.bind("CTRL + SUPER + k", hl.dsp.layout("preselect u"))
hl.bind("CTRL + SUPER + j", hl.dsp.layout("preselect d"))
hl.bind("SUPER + A",        hl.dsp.layout("preselect l"))

-- 鼠标移到右下角 (corner 1 = 右上, 2 = 右下；按原配置保留 1)
hl.bind(mainMod .. " + minus", hl.dsp.cursor.move_to_corner({ corner = 1 }))

-- 鼠标拖拽移动与缩放窗口
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ============================================================================
-- 窗口分组 (Group) 操作
-- ============================================================================
hl.bind(mainMod .. " + g",  hl.dsp.group.toggle())
hl.bind(mainMod .. " + i",  hl.dsp.group.move_window({ direction = "r" }))
hl.bind(shiftMod .. " + i", hl.dsp.group.move_window({ direction = "l" }))
hl.bind(mainMod .. " + o",  hl.dsp.window.deny_from_group())
-- 注：原配置中 SUPER+h/l 同时绑定了组内切换与窗口焦点切换（后者覆盖了前者）。
-- 如需组内标签切换，可改用其他组合键（例如 SUPER + Tab / SUPER + SHIFT + Tab）：
-- hl.bind(mainMod .. " + Tab",  hl.dsp.group.next())
-- hl.bind(shiftMod .. " + Tab", hl.dsp.group.prev())

-- ============================================================================
-- 工作区切换与窗口跨工作区移动 (1-10)
-- ============================================================================
for i = 1, 10 do
    local key = i % 10 -- 10 对应数字键 0
    hl.bind(mainMod .. " + " .. key,  hl.dsp.focus({ workspace = i }))
    hl.bind(shiftMod .. " + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- 滚轮切换现有工作区
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- ============================================================================
-- 窗口大小调整模式 (Submap: resize)
-- ============================================================================
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))

hl.define_submap("resize", function()
    hl.bind("left",  hl.dsp.window.resize({ x = -15, y = 0,   relative = true }), { repeating = true })
    hl.bind("right", hl.dsp.window.resize({ x = 15,  y = 0,   relative = true }), { repeating = true })
    hl.bind("up",    hl.dsp.window.resize({ x = 0,   y = -15, relative = true }), { repeating = true })
    hl.bind("down",  hl.dsp.window.resize({ x = 0,   y = 15,  relative = true }), { repeating = true })

    hl.bind("h",     hl.dsp.window.resize({ x = -15, y = 0,   relative = true }), { repeating = true })
    hl.bind("l",     hl.dsp.window.resize({ x = 15,  y = 0,   relative = true }), { repeating = true })
    hl.bind("k",     hl.dsp.window.resize({ x = 0,   y = -15, relative = true }), { repeating = true })
    hl.bind("j",     hl.dsp.window.resize({ x = 0,   y = 15,  relative = true }), { repeating = true })

    hl.bind("escape",       hl.dsp.submap("reset"))
    hl.bind(mainMod .. " + R", hl.dsp.submap("reset"))
end)

-- ============================================================================
-- 常用应用、启动器、工具与电源菜单（部分按键按 USE_DMS 自动适配）
-- ============================================================================
hl.bind(mainMod .. " + return",    hl.dsp.exec_cmd("kitty --single-instance"))
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd("dolphin"))
hl.bind(shiftMod .. " + d",        hl.dsp.exec_cmd("pkill rofi || ~/bin/rofi -show drun"))
hl.bind(mainMod .. " + x",         hl.dsp.exec_cmd("wlogout"))
hl.bind(alt .. " + q",             hl.dsp.exec_cmd("killall pavucontrol || pavucontrol"))
hl.bind(mainMod .. " + b",         hl.dsp.exec_cmd("killall blueman-manager || blueman-manager"))

if USE_DMS then
    hl.bind(mainMod .. " + d",          hl.dsp.exec_cmd("dms ipc call launcher toggle"))
    hl.bind(mainMod .. " + V",          hl.dsp.exec_cmd("dms ipc call clipboard toggle"))
    hl.bind(shiftMod .. " + w",         hl.dsp.exec_cmd("dms ipc call bar toggle"))
    hl.bind(shiftMod .. " + semicolon", hl.dsp.exec_cmd("dms ipc call lock lock"))
else
    hl.bind(mainMod .. " + d",          hl.dsp.exec_cmd("pkill wofi || wofi --show drun"))
    hl.bind(mainMod .. " + V",          hl.dsp.exec_cmd("copyq toggle"))
    hl.bind(shiftMod .. " + w",         hl.dsp.exec_cmd("killall -SIGUSR1 waybar"))
    hl.bind(shiftMod .. " + semicolon", hl.dsp.exec_cmd("hyprlock"))
end

-- ============================================================================
-- 截图与 OCR , -- 不使用 -z，避免分数缩放冻结层发糊
-- ============================================================================
-- 区域截图保存
hl.bind("PRINT",                 hl.dsp.exec_cmd("mkdir -p ~/Pictures/Screenshots && hyprshot -m region -o ~/Pictures/Screenshots"))
-- hl.bind("SUPER + SHIFT + F23",  hl.dsp.exec_cmd("mkdir -p ~/Pictures/Screenshots && hyprshot -m region -o ~/Pictures/Screenshots"))
-- 区域截图复制
hl.bind(mainMod .. " + PRINT",   hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))
-- 窗口截图
hl.bind(alt .. " + PRINT",       hl.dsp.exec_cmd("mkdir -p ~/Pictures/Screenshots && hyprshot -m window -o ~/Pictures/Screenshots"))
-- 全屏截图
hl.bind(shiftMod .. " + A",      hl.dsp.exec_cmd("mkdir -p ~/Pictures/Screenshots && hyprshot -m output -o ~/Pictures/Screenshots"))
-- 区域截图 + Satty 编辑
hl.bind(shiftMod .. " + S", hl.dsp.exec_cmd('mkdir -p ~/Pictures/Screenshots && grim -g "$(slurp)" - | satty --filename - --copy-command wl-copy --early-exit -o ~/Pictures/Screenshots/$(date +%Y%m%d_%H%M%S).png'))
-- OCR
hl.bind(shiftMod .. " + T",      hl.dsp.exec_cmd("~/bin/ocr-paste.sh --backend grim"))
hl.bind(shiftMod .. " + O",      hl.dsp.exec_cmd("~/bin/ocr-paste.sh --backend grim"))

-- Dunst 通知控制
hl.bind(alt .. " + h", hl.dsp.exec_cmd("~/.config/dunst/dunst-show-all-history.sh"))
hl.bind(alt .. " + c", hl.dsp.exec_cmd("dunstctl close"))
hl.bind(alt .. " + t", hl.dsp.exec_cmd("dunstctl context"))

-- ============================================================================
-- 亮度、音量与媒体控制 (按 USE_DMS 分别对接 DMS IPC 或 SwayOSD)
-- ============================================================================
if USE_DMS then
    hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("dms ipc call brightness increment 5"), { locked = true })
    hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("dms ipc call brightness decrement 5"), { locked = true })

    hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("dms ipc call audio increment 5"),      { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("dms ipc call audio decrement 5"),      { locked = true, repeating = true })
    hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("dms ipc call audio mute"),             { locked = true })
    hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("dms ipc call audio micmute"),          { locked = true })

    hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("dms ipc call mpris playPause"),        { locked = true })
    hl.bind("XF86AudioPause",        hl.dsp.exec_cmd("dms ipc call mpris playPause"),        { locked = true })
    hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("dms ipc call mpris next"),             { locked = true })
    hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("dms ipc call mpris previous"),         { locked = true })
else
    hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("swayosd-client --brightness +5"),                   { locked = true })
    hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness -5"),                   { locked = true })

    hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("swayosd-client --max-volume 150 --output-volume +5"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("swayosd-client --max-volume 150 --output-volume -5"), { locked = true, repeating = true })
    hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"),        { locked = true })
    hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),         { locked = true })
    hl.bind("Caps_lock",             hl.dsp.exec_cmd("swayosd-client --caps-lock-led input19::capslock"))

    hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"),            { locked = true })
    hl.bind("XF86AudioPause",        hl.dsp.exec_cmd("playerctl play-pause"),            { locked = true })
    hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),                  { locked = true })
    hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),              { locked = true })
end

hl.bind(shiftMod .. " + V",      hl.dsp.exec_cmd("playerctl --all-players play-pause"))


-- ============================================================================
-- 缩放
-- ============================================================================

local function zoom_in()
  local current = hl.get_config("cursor.zoom_factor")
  if current < 1 then
    current = 1
  end
  hl.config({ cursor = { zoom_factor = current * 1.25 } })
end

local function zoom_out()
  local current = hl.get_config("cursor.zoom_factor")
  if current < 1 then
    current = 1
  end
  local new_zoom = current / 1.25
  if new_zoom < 1 then
    new_zoom = 1.0
  end
  hl.config({ cursor = { zoom_factor = new_zoom } })
end

local function zoom_reset()
  hl.config({ cursor = { zoom_factor = 1.0 } })
end


hl.bind("SUPER + equal", function()
  zoom_in()
end, { repeating = true })
hl.bind("SUPER + minus", function()
  zoom_out()
end, { repeating = true })
hl.bind("SUPER + KP_ADD", function()
  zoom_in()
end, { repeating = true })
hl.bind("SUPER + KP_SUBTRACT", function()
  zoom_out()
end, { repeating = true })

