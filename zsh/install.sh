#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_ZSHRC="$HOME/.zshrc"
COPY_MODE=false
GH_PROXY="${GH_PROXY:-https://gh-proxy.org}"
GH_PROXY="${GH_PROXY%/}"

for arg in "$@"; do
  case "$arg" in
    --copy) COPY_MODE=true ;;
    *)
      echo "Usage: $0 [--copy]"
      exit 1
      ;;
  esac
done

gh_clone() {
  local repo="$1"
  local dest="$2"
  if [[ -d "$dest" ]]; then
    return 0
  fi
  local prefix=""
  [[ -n "$GH_PROXY" ]] && prefix="${GH_PROXY}/"
  echo "==> Cloning ${repo} -> ${dest}"
  git clone --depth=1 "${prefix}https://github.com/${repo}.git" "$dest"
}

# Install Oh My Zsh!
gh_clone "ohmyzsh/ohmyzsh" "$HOME/.oh-my-zsh"

ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
gh_clone "zsh-users/zsh-syntax-highlighting" "$ZSH_CUSTOM_DIR/plugins/zsh-syntax-highlighting"
gh_clone "zsh-users/zsh-autosuggestions" "$ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions"
gh_clone "Aloxaf/fzf-tab" "$ZSH_CUSTOM_DIR/plugins/fzf-tab"

# Install starship if missing (Arch 优先用 pacman，其余环境再走官方脚本)
if ! command -v starship >/dev/null 2>&1; then
  if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm starship
  elif command -v brew >/dev/null 2>&1; then
    brew install starship
  else
    curl -fsSL https://starship.rs/install.sh | sh -s -- -y
  fi
fi

# 备份已存在且非当前软链的 ~/.zshrc
if [[ -e "$TARGET_ZSHRC" || -L "$TARGET_ZSHRC" ]]; then
  if [[ -L "$TARGET_ZSHRC" && "$(readlink -f "$TARGET_ZSHRC")" == "$SCRIPT_DIR/zshrc" ]]; then
    echo "==> ~/.zshrc 已指向 $SCRIPT_DIR/zshrc"
  else
    BACKUP="$TARGET_ZSHRC.bak.$(date +%Y%m%d%H%M%S)"
    echo "==> 备份原有 ~/.zshrc 到 $BACKUP"
    mv "$TARGET_ZSHRC" "$BACKUP"
  fi
fi

if [[ "$COPY_MODE" == true ]]; then
  cp "$SCRIPT_DIR/zshrc" "$TARGET_ZSHRC"
  echo "==> 已复制 zshrc 到 $TARGET_ZSHRC"
else
  ln -sfn "$SCRIPT_DIR/zshrc" "$TARGET_ZSHRC"
  echo "==> 已创建软链接 $TARGET_ZSHRC -> $SCRIPT_DIR/zshrc"
fi

# 前提安装zsh，然后：
# chsh -s /bin/zsh longyinstudio
# chsh -s /bin/zsh root
