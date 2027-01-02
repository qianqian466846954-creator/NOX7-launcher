param(
    [Parameter(Position = 0)]
    [string]$OutDir = (Join-Path $PSScriptRoot "..\..\..\NOX7-win-build")
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (Test-Path -LiteralPath $OutDir) {
    Write-Error "输出目录已存在，请指定空白路径: $OutDir"
}

$publish = Join-Path $OutDir "publish"
New-Item -ItemType Directory -Path $publish | Out-Null

dotnet publish (Join-Path $PSScriptRoot "NOX7.Launcher\NOX7.Launcher.csproj") `
    -c Release -r win-x64 --self-contained false -o $publish
dotnet publish (Join-Path $PSScriptRoot "NOX7.Watch\NOX7.Watch.csproj") `
    -c Release -r win-x64 --self-contained false -o $publish

Copy-Item (Join-Path $PSScriptRoot "..\README.md") (Join-Path $OutDir "README-启动器-windows.md") -ErrorAction SilentlyContinue

Write-Host "构建完成:" $publish
Write-Host "  NOX7.Launcher.exe   — 主程序（主动播放 / 后台监听）"
Write-Host "  NOX7.Watch.exe      — 仅监听入口，启动主程序 --watch"
Write-Host "  将 NOX7.Watch 加入 Windows 登录项即可冷启动官方 ChatGPT 时播放开场。"