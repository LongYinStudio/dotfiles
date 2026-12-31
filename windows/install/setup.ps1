#Requires -Version 5.1
# Windows 内一次性配置：注册表注入、共享目录映射、应用（winget + Scoop）与 profile 安装
# 推荐在普通用户下双击 setup.cmd（绕过执行策略）；或手动运行：
#   powershell -ExecutionPolicy Bypass -File "\\host.lan\Data\dotfiles\windows\install\setup.ps1"
# 可重复运行。HKLM 注册表段会自动提权，其余保持普通用户上下文（Scoop 要求）。

param(
    [switch]$SkipDevTools,
    [switch]$RegOnly
)

$ErrorActionPreference = "Stop"

function Set-RegValue {
    param($Path, $Name, $Value, $Type = "DWord")
    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type -Force | Out-Null
}

function Test-IsAdmin {
    ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()
    ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not $RegOnly) {
    if (-not (Test-IsAdmin)) {
        Write-Host "==> 提权写入 HKLM 注册表..." -ForegroundColor Cyan
        Start-Process powershell -Verb RunAs -Wait -ArgumentList @(
            "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$PSCommandPath`"", "-RegOnly"
        )
    } else {
        Write-Host "==> 请以普通用户运行本脚本（Scoop 不支持管理员）" -ForegroundColor Yellow
        exit 1
    }
}

if ($RegOnly) {
    Write-Host "==> 配置 RemoteApp / 开发者模式注册表..." -ForegroundColor Cyan

    # 允许 RemoteApp 启动任意程序（win pwsh / win 'C:\...\app.exe' 必需）
    Set-RegValue "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Terminal Server\TSAppAllowList" "fDisabledAllowList" 1
    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" "fAllowUnlistedRemotePrograms" 1

    # 开发者模式：普通用户可创建符号链接
    Set-RegValue "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" "AllowDevelopmentWithoutDevLicense" 1
    Set-RegValue "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" "AllowAllTrustedApps" 1

    # 使用服务端键盘布局、关闭网络发现提示、关闭自动管理员登录、启用 UAC
    Set-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layout" "IgnoreRemoteKeyboardLayout" 1
    if (-not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\Network\NewNetworkWindowOff")) {
        New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Network\NewNetworkWindowOff" -Force | Out-Null
    }
    Set-RegValue "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" "AutoAdminLogon" "0" "String"
    Set-RegValue "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" "EnableLUA" 1

    exit 0
}

# 外部命令可能往 stderr 写警告，临时放宽错误偏好，避免 5.1 误判为终止异常
function Invoke-External {
    param([string]$Command)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        cmd /c "$Command >nul 2>&1"
        return $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prev
    }
}

Write-Host "==> 映射宿主共享目录为 D: ..." -ForegroundColor Cyan
$share = "\\host.lan\Data"
$prev = $ErrorActionPreference
$ErrorActionPreference = "Continue"
$existing = net use 2>$null | Select-String -Pattern ([regex]::Escape($share))
$ErrorActionPreference = $prev
if ($existing) {
    Write-Host "    共享目录已映射" -ForegroundColor Green
} elseif ((Invoke-External "net use D: $share /persistent:yes") -eq 0) {
    Write-Host "    D: -> $share" -ForegroundColor Green
} else {
    # D: 常被本地盘占用，映射失败不影响使用，UNC 路径始终可用
    Write-Host "    D: 已被占用，跳过映射（直接用 $share 访问即可）" -ForegroundColor Yellow
}

Write-Host "==> 安装基础应用 (winget)..." -ForegroundColor Cyan
foreach ($id in @("Microsoft.WindowsTerminal", "Microsoft.PowerShell")) {
    $code = Invoke-External "winget install --id $id --exact --silent --accept-package-agreements --accept-source-agreements"
    if ($code -eq 0) {
        Write-Host "    $id ok" -ForegroundColor Green
    } else {
        Write-Host "    跳过 $id（已安装或失败）" -ForegroundColor Yellow
    }
}

if (-not $SkipDevTools) {
    Write-Host "==> 安装 Scoop 与开发工具..." -ForegroundColor Cyan
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
            Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
            scoop install git
        } else {
            scoop update > $null
        }

        # 先装 aria2，后续 bucket 和大包自动多线程加速下载
        if (-not (Get-Command aria2c -ErrorAction SilentlyContinue)) {
            scoop install aria2
        }
        scoop config aria2-warning-enabled false > $null

        $installedBuckets = @((scoop bucket list).Name)
        foreach ($bucket in @('extras', 'versions', 'nerd-fonts', 'main')) {
            if ($installedBuckets -notcontains $bucket) {
                Write-Host "    添加 bucket: $bucket" -ForegroundColor Yellow
                scoop bucket add $bucket
            }
        }

        $scoopPackages = @(
            '7zip',
            'aria2',
            'bat',
            'btop',
            'curl',
            'delta',
            'duf',
            'dust',
            'everything',
            'eza',
            'fd',
            'fnm',
            'fzf',
            'gcc',
            'gh',
            'git',
            'gsudo',
            'JetBrainsMono-NF',
            'jq',
            'lazygit',
            'less',
            'make',
            'Maple-Mono-NF-CN',
            'mise',
            'neovim',
            'ripgrep',
            'scrcpy',
            'snipaste',
            'sqlite',
            'starship',
            'tar',
            'tokei',
            'tree-sitter',
            'unzip',
            'vcredist2022',
            'wget',
            'which',
            'yazi',
            'zoxide'
        )
        scoop install $scoopPackages

        # 用 fnm 安装并设置默认 Node.js LTS（仅当尚未通过 fnm 安装过任何版本时）
        if (Get-Command fnm -ErrorAction SilentlyContinue) {
            $fnmList = (fnm list 2>$null | Out-String)
            if ($fnmList -notmatch 'v\d+') {
                Write-Host "==> 使用 fnm 安装 Node.js LTS..." -ForegroundColor Cyan
                if (-not $env:FNM_NODE_DIST_MIRROR) {
                    $env:FNM_NODE_DIST_MIRROR = "https://mirrors.ustc.edu.cn/node"
                }
                fnm install --lts
                fnm default lts-latest
            }
        }
    } finally {
        $ErrorActionPreference = $prev
    }

    Write-Host "==> 配置 Windows Terminal 默认 Shell 与字体..." -ForegroundColor Cyan
    $wtDir = Join-Path $env:LOCALAPPDATA "Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
    $wtSettings = Join-Path $wtDir "settings.json"
    $pwsh7Guid = "{574e775e-4f2a-5b96-ac1e-a2962a402336}"
    $wtFont = "Maple Mono NF CN" # 可按需改为 "JetBrainsMono Nerd Font"
    try {
        if (-not (Test-Path $wtDir)) {
            New-Item -ItemType Directory -Path $wtDir -Force | Out-Null
        }
        if (Test-Path $wtSettings) {
            $raw = Get-Content -LiteralPath $wtSettings -Raw -Encoding UTF8
            # PowerShell 5.1 的 ConvertFrom-Json 不支持 // 注释行，先剥离
            $clean = $raw -replace '(?m)^\s*//.*$', ''
            $json = $clean | ConvertFrom-Json
        } else {
            $json = [PSCustomObject]@{
                '$schema' = "https://aka.ms/terminal-json-settings"
            }
        }
        $json | Add-Member -MemberType NoteProperty -Name "defaultProfile" -Value $pwsh7Guid -Force
        if (-not ($json.PSObject.Properties.Name -contains "profiles") -or $null -eq $json.profiles) {
            $json | Add-Member -MemberType NoteProperty -Name "profiles" -Value ([PSCustomObject]@{}) -Force
        }
        if (-not ($json.profiles.PSObject.Properties.Name -contains "defaults") -or $null -eq $json.profiles.defaults) {
            $json.profiles | Add-Member -MemberType NoteProperty -Name "defaults" -Value ([PSCustomObject]@{}) -Force
        }
        if (-not ($json.profiles.defaults.PSObject.Properties.Name -contains "font") -or $null -eq $json.profiles.defaults.font) {
            $json.profiles.defaults | Add-Member -MemberType NoteProperty -Name "font" -Value ([PSCustomObject]@{}) -Force
        }
        $json.profiles.defaults.font | Add-Member -MemberType NoteProperty -Name "face" -Value $wtFont -Force
        $out = $json | ConvertTo-Json -Depth 20
        [System.IO.File]::WriteAllText($wtSettings, $out, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "    defaultProfile -> PowerShell 7 ($pwsh7Guid), font -> $wtFont" -ForegroundColor Green
    } catch {
        Write-Host "    配置 Windows Terminal settings.json 失败（可手动在设置里切换默认 Shell 与字体）: $_" -ForegroundColor Yellow
    }

    Write-Host "==> 配置 PowerShell 7 profile..." -ForegroundColor Cyan
    # 显式指向 PowerShell 7 的 profile（本脚本可能在 Windows PowerShell 5.1 下运行）
    $ps7Profile = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PowerShell\Microsoft.PowerShell_profile.ps1"
    $profileDir = Split-Path -Parent $ps7Profile
    if (-not (Test-Path $profileDir)) {
        New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    }
    $profileTarget = Join-Path (Split-Path -Parent $PSCommandPath) "powershell.ps1"
    try {
        New-Item -ItemType SymbolicLink -Path $ps7Profile -Target $profileTarget -Force | Out-Null
        Write-Host "    $ps7Profile -> $profileTarget" -ForegroundColor Green
    } catch {
        # 未开启开发者模式时无法建符号链接，退化为复制
        Copy-Item -Path $profileTarget -Destination $ps7Profile -Force
        Write-Host "    无法创建符号链接，已复制 profile 到 $ps7Profile" -ForegroundColor Yellow
    }
    Write-Host "==> 配置 Neovim 目录软链..." -ForegroundColor Cyan
    $nvimSource = (Resolve-Path (Join-Path (Split-Path -Parent $PSCommandPath) "..\..\nvim")).Path
    $nvimTarget = Join-Path $env:LOCALAPPDATA "nvim"
    $nvimParent = Split-Path -Parent $nvimTarget
    if (-not (Test-Path $nvimParent)) {
        New-Item -ItemType Directory -Path $nvimParent -Force | Out-Null
    }
    $existingNvim = Get-Item -LiteralPath $nvimTarget -Force -ErrorAction SilentlyContinue
    if ($existingNvim -and -not ($existingNvim.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        Write-Host "    $nvimTarget 已存在非软链目录，跳过覆盖（如需接管请先手动备份删除）" -ForegroundColor Yellow
    } else {
        try {
            New-Item -ItemType SymbolicLink -Path $nvimTarget -Target $nvimSource -Force | Out-Null
            Write-Host "    $nvimTarget -> $nvimSource" -ForegroundColor Green
        } catch {
            Write-Host "    无法创建 Neovim 符号链接（请先启用开发者模式后重试）" -ForegroundColor Yellow
        }
    }
}

Write-Host "`n==> Setup complete!（若为首次写入注册表，建议 win --stop && win --start 重启一次使策略完全生效）" -ForegroundColor Green
