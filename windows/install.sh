#!/usr/bin/env bash
# 宿主侧安装脚本：检查依赖、生成 .env、安装桌面入口与 systemd timer
# 默认使用 podman，可通过 --runtime docker 或 WIN_RUNTIME=docker 切换
set -euo pipefail

WIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WIN_BIN="$WIN_DIR/bin/win"
APPS_DIR="$HOME/.local/share/applications"
ICONS_DIR="$HOME/.local/share/icons/hicolor/scalable/apps"
SYSTEMD_DIR="$HOME/.config/systemd/user"

# 运行时解析优先级：命令行 > 环境变量 > .env > podman
ARG_RUNTIME=""
while (( $# > 0 )); do
  case "$1" in
    --runtime=*) ARG_RUNTIME="${1#*=}"; shift ;;
    --runtime)   ARG_RUNTIME="${2:-}"; shift 2 ;;
    *) printf '未知参数: %s\n' "$1" >&2; exit 1 ;;
  esac
done

SHELL_RUNTIME="${WIN_RUNTIME:-}"
if [[ -f "$WIN_DIR/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$WIN_DIR/.env"
  set +a
fi
RUNTIME="${ARG_RUNTIME:-${SHELL_RUNTIME:-${WIN_RUNTIME:-podman}}}"

info()  { printf '==> %s\n' "$*"; }
warn()  { printf '[warn] %s\n' "$*" >&2; }
error() { printf '[error] %s\n' "$*" >&2; exit 1; }

check_deps() {
  info "检查依赖 (运行时: $RUNTIME)..."
  case "$RUNTIME" in
    podman|docker) ;;
    *) error "WIN_RUNTIME 只能是 podman 或 docker，当前为: $RUNTIME" ;;
  esac
  local missing=()
  local cmd
  for cmd in "$RUNTIME" xfreerdp3 jq; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
  done
  if (( ${#missing[@]} > 0 )); then
    error "缺少依赖: ${missing[*]}（Arch: sudo pacman -S podman podman-compose freerdp jq；Ubuntu: sudo apt install podman podman-compose freerdp3-x11 jq）"
  fi
  # compose 后端
  if [[ "$RUNTIME" == "podman" ]]; then
    if ! command -v podman-compose >/dev/null 2>&1 && ! podman compose version >/dev/null 2>&1; then
      warn "未找到 podman-compose / podman compose 插件，首次创建容器会失败：Arch 安装 podman-compose"
    fi
  else
    docker compose version >/dev/null 2>&1 || error "缺少 docker compose v2 插件"
  fi
  command -v notify-send >/dev/null 2>&1 || warn "未找到 notify-send，将只在终端输出通知"
  if ! command -v wmctrl >/dev/null 2>&1 \
     && ! command -v hyprctl >/dev/null 2>&1 \
     && ! command -v niri >/dev/null 2>&1; then
    warn "未检测到窗口管理工具（wmctrl/hyprctl/niri），窗口聚焦与 RemoteApp 辅助窗口隐藏将跳过（RDP 仍可用）"
  fi
}

check_kvm() {
  info "检查 KVM..."
  if [[ ! -r /dev/kvm || ! -w /dev/kvm ]]; then
    error "无法访问 /dev/kvm：请在 BIOS 开启虚拟化，并确认已加载 kvm 模块；Windows 虚拟机依赖硬件虚拟化"
  fi
}

check_runtime_access() {
  info "检查 $RUNTIME 可用性..."
  local current_user
  current_user="$(id -un)"
  if [[ "$RUNTIME" == "podman" ]]; then
    # rootless podman 需要 /dev/kvm 权限（kvm 组）与 user namespaces
    if ! id -nG "$current_user" | tr ' ' '\n' | grep -qx kvm; then
      warn "当前用户不在 kvm 组，rootless podman 可能无法访问 /dev/kvm：sudo usermod -aG kvm \"$current_user\" 后重新登录"
    fi
    podman info >/dev/null 2>&1 || error "podman 不可用，请检查 user namespaces / subuid / subgid 配置"
  else
    docker info >/dev/null 2>&1 || error "Docker 守护进程不可用，请确认 docker.service 已启动，且当前用户已加入 docker 组"
    if ! id -nG "$current_user" | tr ' ' '\n' | grep -qx docker; then
      warn "当前用户不在 docker 组，执行: sudo usermod -aG docker \"$current_user\" 后重新登录"
    fi
  fi
}

setup_env() {
  info "配置 .env..."
  if [[ -f "$WIN_DIR/.env" ]]; then
    echo "    .env 已存在"
    if [[ -n "$ARG_RUNTIME" || -n "$SHELL_RUNTIME" ]]; then
      if grep -q '^WIN_RUNTIME=' "$WIN_DIR/.env"; then
        sed -i "s|^WIN_RUNTIME=.*|WIN_RUNTIME=$RUNTIME|" "$WIN_DIR/.env"
      else
        sed -i "1i WIN_RUNTIME=$RUNTIME" "$WIN_DIR/.env"
      fi
      echo "    已将 .env 中 WIN_RUNTIME 更新为 $RUNTIME"
    fi
  else
    cp "$WIN_DIR/.env.example" "$WIN_DIR/.env"
    sed -i "s|^WIN_RUNTIME=.*|WIN_RUNTIME=$RUNTIME|" "$WIN_DIR/.env"
    warn "已生成 windows/.env，请编辑填入 WIN_USER / WIN_PASS 后再启动容器"
  fi
}

render() {
  local src="$1"
  local dst="$2"
  sed "s|@WIN_BIN@|$WIN_BIN|g" "$src" > "$dst"
}

install_bin() {
  info "安装 win 命令软链..."
  local dir
  for dir in "$HOME/.local/bin" "$HOME/bin"; do
    mkdir -p "$dir"
    ln -sf "$WIN_BIN" "$dir/win"
    echo "    $dir/win -> $WIN_BIN"
  done
}

install_icons() {
  info "安装桌面图标..."
  mkdir -p "$ICONS_DIR"
  cp "$WIN_DIR/icons/windows.svg" "$ICONS_DIR/windows.svg"
  cp "$WIN_DIR/icons/windows.svg" "$ICONS_DIR/win-desktop.svg"
  cp "$WIN_DIR/icons/powershell.svg" "$ICONS_DIR/powershell.svg"
  cp "$WIN_DIR/icons/powershell.svg" "$ICONS_DIR/win-pwsh.svg"
  echo "    $ICONS_DIR/{windows,win-desktop,powershell,win-pwsh}.svg"
  if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    local hicolor_dir="$HOME/.local/share/icons/hicolor"
    if [[ -f "$hicolor_dir/index.theme" ]]; then
      gtk-update-icon-cache -f -t "$hicolor_dir" >/dev/null 2>&1 || true
    else
      gtk-update-icon-cache -f -t --ignore-theme-index "$hicolor_dir" >/dev/null 2>&1 || true
    fi
  fi
  if command -v xdg-icon-resource >/dev/null 2>&1; then
    xdg-icon-resource forceupdate >/dev/null 2>&1 || true
  fi
  if command -v dbus-send >/dev/null 2>&1; then
    dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:0 >/dev/null 2>&1 || true
  fi
}

install_desktop() {
  info "安装桌面入口..."
  mkdir -p "$APPS_DIR"
  local f
  for f in "$WIN_DIR"/desktop/*.desktop; do
    render "$f" "$APPS_DIR/$(basename "$f")"
    echo "    $APPS_DIR/$(basename "$f")"
  done
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true
  fi
  if command -v kbuildsycoca6 >/dev/null 2>&1; then
    kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
  fi
}

install_systemd() {
  info "安装 systemd user timer..."
  mkdir -p "$SYSTEMD_DIR"
  render "$WIN_DIR/systemd/windows-autostop.service" "$SYSTEMD_DIR/windows-autostop.service"
  cp "$WIN_DIR/systemd/windows-autostop.timer" "$SYSTEMD_DIR/windows-autostop.timer"
  if command -v systemctl >/dev/null 2>&1 && systemctl --user list-units >/dev/null 2>&1; then
    systemctl --user daemon-reload
    systemctl --user enable --now windows-autostop.timer
    echo "    windows-autostop.timer 已启用（空闲 10 分钟自动停机）"
  else
    warn "当前会话无法连接 systemd --user，请手动执行: systemctl --user daemon-reload && systemctl --user enable --now windows-autostop.timer"
  fi
}

main() {
  check_deps
  check_kvm
  check_runtime_access
  setup_env
  install_bin
  install_icons
  install_desktop
  install_systemd
  info "完成。首次使用："
  echo "    win --start                 # 按 .env 中 WIN_RUNTIME=$RUNTIME 自动创建并启动容器"
  echo "    win                         # 打开桌面；win pwsh 打开单个程序"
  echo "    进入 Windows 后运行 install/setup.cmd（或 setup.ps1）开启 RemoteApp 白名单与开发工具"
  echo "    切换运行时：改 windows/.env 的 WIN_RUNTIME，或 WIN_RUNTIME=docker win --start"
}

main "$@"
