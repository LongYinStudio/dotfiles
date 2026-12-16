#!/usr/bin/env bash
set -euo pipefail

directory="${1:-$HOME/Pictures/wallpaper}"

if [ -d "$directory" ]; then
	random_background=$(find "$directory" -maxdepth 1 -type f \
		\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
		-print0 | shuf -z -n 1 | tr -d '\0')

	if [ -n "$random_background" ]; then
		# hyprpaper v0.8+ 移除 unload/preload，直接通过 wallpaper 指令应用到全部显示器
		hyprctl hyprpaper wallpaper ",$random_background,cover"
	fi
fi
