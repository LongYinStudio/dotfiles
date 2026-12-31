# Windows in Docker / Podman

在 Linux 宿主机上用 `ghcr.io/dockur/windows` 通过 KVM 运行完整 Windows 11，
通过 RDP / RemoteApp 把桌面或单个程序接入当前桌面环境。

宿主侧由 `install.sh` 完成依赖检查与安装，Windows 内通过 `install/setup.ps1` 注入注册表与安装工具；
容器运行时默认 **podman**，可一键切到 **docker**。

## 前置条件

- CPU 支持虚拟化且 BIOS 已开启，`/dev/kvm` 可读写
- 已安装 `xfreerdp3`、`jq`（可选 `notify-send`；窗口聚焦/RemoteApp 辅助窗口隐藏按会话自动适配 KDE/XWayland、Hyprland、niri，无需额外配置），以及所选运行时：
  - **podman**（默认）：`podman` + `podman-compose`（Arch: `sudo pacman -S podman podman-compose freerdp jq`），rootless 需当前用户在 `kvm` 组
  - **docker**：`docker` + compose v2 插件（Arch: `sudo pacman -S docker docker-compose freerdp jq`），当前用户需在 `docker` 组

## 安装

```bash
./windows/install.sh                 # 默认 podman
./windows/install.sh --runtime=docker # 或直接用 docker
```

脚本会检查依赖与 `/dev/kvm`、生成 `.env`（含 `WIN_RUNTIME`）、安装 `win` 软链（`~/.local/bin/win` 与 `~/bin/win`）、桌面图标（`~/.local/share/icons/hicolor/scalable/apps/`）、`.desktop` 入口和 systemd user timer（空闲 10 分钟自动停机）。

编辑 `windows/.env` 填入 `WIN_USER` / `WIN_PASS`，然后：

```bash
win --start      # 按当前运行时自动创建并启动容器，无需手动敲 compose
win              # 打开 Windows 桌面
```

## Windows 内初始化（一次性）

在 Windows 里以**普通用户**双击 `install/setup.cmd` 即可（自动绕过执行策略，默认安装全部；若只需注册表与基础应用，可加 `-SkipDevTools`）。
等效的手动命令（普通用户 PowerShell）：

```powershell
powershell -ExecutionPolicy Bypass -File "\\host.lan\Data\dotfiles\windows\install\setup.ps1"
```

这一步会：
1. 自动提权写入 RemoteApp 白名单、开发者模式（符号链接）、UAC 等注册表项（`HKLM` 段完成后切回普通用户）
2. 映射 `\\host.lan\Data` 为 `D:`（若 `D:` 已被占用则跳过，可直接用 UNC 路径）
3. 用 `winget` 安装基础应用（`Microsoft.WindowsTerminal`、`Microsoft.PowerShell`）
4. 用 **Scoop** 添加 `extras` / `versions` / `nerd-fonts` / `main` bucket，安装工具与字体
   （先装 `aria2` 加速，再装 `7zip`、`bat`、`btop`、`curl`、`delta`、`duf`、`dust`、`everything`、`eza`、`fd`、`fnm`、`fzf`、`gcc`、`gh`、`git`、`gsudo`、`JetBrainsMono-NF`、`jq`、`lazygit`、`less`、`make`、`Maple-Mono-NF-CN`、`mise`、`neovim`、`ripgrep`、`scrcpy`、`snipaste`、`sqlite`、`starship`、`tar`、`tokei`、`tree-sitter`、`unzip`、`vcredist2022`、`wget`、`which`、`yazi`、`zoxide`，并通过 `fnm` 安装默认 Node.js LTS）
5. 配置 **Windows Terminal** 默认配置文件为 PowerShell 7、默认字体为 `Maple Mono NF CN`（可改为 `JetBrainsMono Nerd Font`），把 `install/powershell.ps1` 软链到 PowerShell 7 的 `$PROFILE`（`starship` / `zoxide` / `fnm` / `mise`、OSC 7 目录同步、`v` → `nvim`、`lg` → `lazygit`、`cat` → `bat`、`ls/la/ll/l` → `eza`、Emacs 风格键位），并软链 `../nvim` 到 `%LOCALAPPDATA%\nvim`。

**不运行它的话，RemoteApp（`win pwsh`）无法启动任意程序**，只能打开完整桌面。

## 切换 podman / docker

三处任选其一，切换后下次 `win` 自动用新运行时：

```bash
# 1. 永久切换：改 windows/.env
WIN_RUNTIME=docker

# 2. 单次覆盖
WIN_RUNTIME=docker win --start

# 3. 重装宿主组件时指定
./windows/install.sh --runtime=docker
```

**注意**：podman 与 docker 各自维护独立的容器，切换后首次 `win` 会用新运行时重新创建 `windows` 容器；
但系统盘是 `./storage` 共享目录，因此**无需重装 Windows**，两个运行时共用同一块虚拟磁盘（同一时间只应运行其中一个）。

## 使用

```bash
win                                            # 打开 Windows 桌面
win pwsh                                       # 以 RemoteApp 打开 PowerShell
win 'C:\Program Files\App\app.exe'             # 打开任意 Windows 程序
win --start                                    # 启动容器（不存在则自动创建）
win --up                                       # 用 compose 重建/更新容器
win --stop                                     # 停止容器并断开 RDP
win --autostop                                 # 手动检查空闲停机（timer 每分钟调用）
```

也可从桌面入口「Windows Desktop」「Windows PowerShell」启动。

## 文件说明

| 路径 | 作用 |
|---|---|
| `docker-compose.yml` | 容器定义（Windows 11 / 8G / 8 核 / 32G，RDP 3389，Web 8006），podman/docker 通用 |
| `bin/win` | bash 版运行时抽象、启停、RDP/RemoteApp、空闲停机脚本 |
| `install.sh` | 宿主侧安装，支持 `--runtime=podman\|docker` |
| `install/setup.cmd` | Windows 内一键启动器（Bypass 执行策略） |
| `install/setup.ps1` | Windows 内一次性注册表与工具安装 |
| `install/powershell.ps1` | PowerShell 7 profile（starship / zoxide / eza / 键位） |
| `systemd/` | `windows-autostop.service` / `.timer` 模板 |
| `desktop/` | 桌面入口模板 |
| `icons/` | Windows 与 PowerShell 桌面/窗口 SVG 图标 |

`windows/storage/`（虚拟磁盘）与 `windows/.env` 已加入 `.gitignore`。
