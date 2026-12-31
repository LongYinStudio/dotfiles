# PowerShell 7 profile
# 由 setup.ps1 软链到 $PROFILE

if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (&starship init powershell)
}
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}
if (Get-Command fnm -ErrorAction SilentlyContinue) {
    if (-not $env:FNM_NODE_DIST_MIRROR) {
        $env:FNM_NODE_DIST_MIRROR = "https://mirrors.ustc.edu.cn/node"
    }
    fnm env --use-on-cd --shell powershell | Out-String | Invoke-Expression
}
if (Get-Command mise -ErrorAction SilentlyContinue) {
    (&mise activate pwsh) | Out-String | Invoke-Expression
}

# 每次命令前发送 OSC 7 序列，让终端同步当前工作目录
$prompt = ""
function Invoke-Starship-PreCommand {
    $current_location = $executionContext.SessionState.Path.CurrentLocation
    if ($current_location.Provider.Name -eq "FileSystem") {
        $ansi_escape = [char]27
        $provider_path = $current_location.ProviderPath -replace "\\", "/"
        $prompt = "$ansi_escape]7;file://${env:COMPUTERNAME}/${provider_path}$ansi_escape\"
    }
    $host.ui.Write($prompt)
}

# Aliases & Editor
if (Get-Command nvim -ErrorAction SilentlyContinue) {
    $env:EDITOR = "nvim"
    Set-Alias -Name v -Value nvim
}
if (Get-Command lazygit -ErrorAction SilentlyContinue) {
    Set-Alias -Name lg -Value lazygit
}
if (Get-Command bat -ErrorAction SilentlyContinue) {
    Remove-Item Alias:cat -Force -ErrorAction SilentlyContinue
    Set-Alias -Name cat -Value bat
}

if (Get-Command eza -ErrorAction SilentlyContinue) {
    function ls { eza --color=auto --icons=auto --group-directories-first @args }
    function la { eza --color=auto --icons=auto --group-directories-first --all --git @args }
    function ll { eza --color=auto --icons=auto --group-directories-first --all --git --long @args }
    function l { ll @args }
}

# Key bindings (Emacs 风格)
Set-PSReadlineKeyHandler -Chord Ctrl+d -Function DeleteCharOrExit
Set-PSReadlineKeyHandler -Chord Ctrl+a -Function BeginningOfLine
Set-PSReadlineKeyHandler -Chord Ctrl+e -Function EndOfLine
