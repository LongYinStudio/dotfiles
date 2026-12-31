#!/bin/bash

# package manager (yum dnf opkg pkg 很少用了，自行添加)
get_package_manager() {
  if command -v apt-get >/dev/null 2>&1; then
    echo "sudo apt-get install -y"
  elif command -v pacman >/dev/null 2>&1; then
    echo "sudo pacman -S --needed --noconfirm"
  elif command -v brew >/dev/null 2>&1; then
    echo "brew install"
  else
    echo 'Can not use.'
    exit 0
  fi
}

pacMan=$(get_package_manager)

#       mysql, sqlite, mysql, redis, postgres
$pacMan mycli # litecli mssql-cli iredis pgcli # rainfrog
#       ip计算 计算器 https://github.com/alt-romes/programmer-calculator
$pacMan ipcalc bc # qalculate
# 同步备份
$pacMan rsync rclone # rclone-browser
# 各种查看系统信息的软件
$pacMan btop htop cpufetch duf gdu # glances plasma-systemmonitor hardinfo2 sysmontask mission-center resources cpu-x
$pacMan zsh ffmpeg tree tmux tldr  # kdeconnect, tldr 推荐换成 tealdeer
$pacMan figlet net-tools jq jd bat curl git wget \
  neofetch onefetch trash-cli imagemagick transmission-cli \
  unzip unrar p7zip gping navi choose aria2 # cloc
#       文件转换 翻译
$pacMan pandoc translate-shell
# 容器 podman-desktop pods
# $pacMan docker podman lazydocker

# 使用eza替代exa，因为eza基于rust且更新频繁
if command -v pacman >/dev/null 2>&1; then
  sudo pacman -S --needed fd networkmanager traceroute neovim vim sqlite lux-dl inetutils dnsutils atuin \
    github-cli vhs yazi zoxide git-delta starship fzf tokei lazygit mise ripgrep fd dust eza # ttf-nerd-fonts-symbols-mono kitty wezterm xdg-utils
elif command -v brew >/dev/null 2>&1; then
  # mac 内置traceroute
  brew install fd neovim vim sqlite lux inetutils coreutils atuin gh vhs yazi zoxide git-delta starship fzf \
    tokei lazygit mise ripgrep fd dust eza # coreutils includes realpath, ln, etc
  # brew install --cask kitty wezterm
elif command -v apt >/dev/null 2>&1; then
  sudo apt install -y extrepo
  sudo extrepo enable mise
  sudo apt install -y mise
  eval "$(mise activate zsh)"
  mise use -g lazygit@latest neovim@latest starship@latest zoxide@latest atuin@latest delta@latest \
    fzf@latest tokei@latest ripgrep@latest eza@latest fd@latest dust@latest gh@latest sqlite@latest yazi@latest \
    vim@latest
  sudo apt update
  sudo apt-get install -y traceroute dnsutils # kitty xdg-utils network-manager
  # 需要手动安装 lux
fi

mise use -g java@openjdk-17 maven@latest # java@openjdk-21 java@openjdk-25

export RUSTUP_DIST_SERVER=https://mirrors.tuna.tsinghua.edu.cn/rustup
export RUSTUP_UPDATE_ROOT=https://mirrors.tuna.tsinghua.edu.cn/rustup/rustup
[ -x "$(command -v cargo)" ] || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
rustup toolchain list | grep -q '^stable' || rustup install stable
[ -x "$(command -v mdcat)" ] || cargo install mdcat
# [ -x "$(command -v kugou-tui)" ] || cargo install kugou-tui
