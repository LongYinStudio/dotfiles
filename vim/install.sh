#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_VIMRC="$HOME/.vimrc"
COPY_MODE=false
INSTALL_PLUGINS=true
# 默认使用 gh-proxy（gh-proxy.com 目前 git clone 触发 429，故默认用 gh-proxy.org；可用环境变量 GH_PROXY 覆盖）
GH_PROXY="${GH_PROXY:-https://gh-proxy.org}"

for arg in "$@"; do
  case "$arg" in
    --copy) COPY_MODE=true ;;
    --no-plugins) INSTALL_PLUGINS=false ;;
    *)
      echo "Usage: $0 [--copy] [--no-plugins]"
      exit 1
      ;;
  esac
done

# 备份已存在且非当前软链的 ~/.vimrc
if [[ -e "$TARGET_VIMRC" || -L "$TARGET_VIMRC" ]]; then
  if [[ -L "$TARGET_VIMRC" && "$(readlink -f "$TARGET_VIMRC")" == "$SCRIPT_DIR/vimrc" ]]; then
    echo "==> ~/.vimrc 已指向 $SCRIPT_DIR/vimrc"
  else
    BACKUP="$TARGET_VIMRC.bak.$(date +%Y%m%d%H%M%S)"
    echo "==> 备份原有 ~/.vimrc 到 $BACKUP"
    mv "$TARGET_VIMRC" "$BACKUP"
  fi
fi

if [[ "$COPY_MODE" == true ]]; then
  cp "$SCRIPT_DIR/vimrc" "$TARGET_VIMRC"
  echo "==> 已复制 vimrc 到 $TARGET_VIMRC"
else
  ln -sfn "$SCRIPT_DIR/vimrc" "$TARGET_VIMRC"
  echo "==> 已创建软链接 $TARGET_VIMRC -> $SCRIPT_DIR/vimrc"
fi

if [[ "$INSTALL_PLUGINS" == true ]]; then
  GH_PROXY="${GH_PROXY%/}"
  if [[ ! -f "$HOME/.vim/autoload/plug.vim" ]]; then
    echo "==> Installing vim-plug via $GH_PROXY ..."
    curl -fLo "$HOME/.vim/autoload/plug.vim" --create-dirs \
      "${GH_PROXY}/https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim"
  fi
  echo "==> Installing / updating Vim plugins via $GH_PROXY ..."
  vim \
    --cmd "let g:plug_url_format='${GH_PROXY}/https://github.com/%s.git'" \
    --cmd "let g:plug_threads=4" \
    +'PlugInstall --sync' +qall
  echo "==> Done!"
else
  echo "==> 已跳过插件安装（纯原生模式可直接使用）"
fi
