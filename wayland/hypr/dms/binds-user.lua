-- Your keybinds. dms setup never overwrites this file.
-- Loaded after binds.lua: binding a stock key here replaces it, hl.unbind("SUPER + X") frees it.
-- Saving in the DMS keybind editor rewrites this file and keeps only hl.bind/hl.unbind lines.

hl.unbind("ALT + space")
hl.bind("ALT + space", hl.dsp.exec_cmd("dms ipc call dot open launcher"), { description = "DankDot: Open Launcher" })
