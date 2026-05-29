# 火灵 (huoling) Skill 安装脚本 — Windows
# 将 skills/huoling/ 同步到各平台项目级目录

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Source = Join-Path $Root "skills\huoling"

if (-not (Test-Path $Source)) {
    Write-Error "源目录不存在: $Source"
}

$Targets = @(
    (Join-Path $Root ".cursor\skills\huoling"),
    (Join-Path $Root ".claude\skills\huoling"),
    (Join-Path $Root ".agents\skills\huoling"),
    (Join-Path $Root ".github\skills\huoling")
)

function Sync-Skill {
    param([string]$Dest)
    if (Test-Path $Dest) {
        Remove-Item -Recurse -Force $Dest
    }
    $Parent = Split-Path -Parent $Dest
    if (-not (Test-Path $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    Copy-Item -Recurse -Force $Source $Dest
    Write-Host "已同步: $Dest"
}

foreach ($target in $Targets) {
    Sync-Skill -Dest $target
}

Write-Host ""
Write-Host "Huoling skill install complete."
Write-Host "Source:" $Source
Write-Host "Synced: .cursor, .claude, .agents, .github/skills/huoling"
Write-Host "OpenClaw uses source directory above."
