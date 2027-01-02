# 方舟 v07 · Windows ChatGPT 注入版

与 macOS 版相同理念的**独立叠加层**：监听官方 Windows 桌面版 ChatGPT 进程，在冷启动时播放 25 秒开场，ENTER 后收缩叠到主窗口；不修改、不注入官方客户端二进制。

## 与 macOS 版的差异

| 能力 | macOS | Windows（本目录） |
|------|--------|-------------------|
| 进程监听 / 冷启动触发 | ✓ | ✓ |
| 正片 intro + VO/SFX + 配乐 | ✓ | ✓（NAudio + MediaElement） |
| ENTER 1.32s 收缩交接 | ✓ | ✓ |
| 菜单栏透明度 / 托盘控制 | ✓ | ✓（系统托盘） |
| HEVC Alpha 壁纸 `portrait.mov` | ✓ | 暂用 `idle.mp4` 低透明度叠层（无人物 Alpha） |

媒体与时间线沿用 `启动器/工程/Media/manifest.json`，构建时从同源 `Media` 目录复制。

## 环境

- Windows 10/11 x64
- [.NET 8 桌面运行时](https://dotnet.microsoft.com/download/dotnet/8.0)（若未随构建自带运行时）
- 已安装官方 **ChatGPT 桌面版**（进程名一般为 `ChatGPT.exe`）

## 构建

在 `启动器-windows/工程` 下：

```powershell
.\build.ps1 "$env:USERPROFILE\Desktop\NOX7-win-build"
```

输出目录**必须尚不存在**。产物在 `publish` 子目录：

- `NOX7.Launcher.exe` — 主程序；直接双击为主动播放，带 `--watch` 为仅监听
- `NOX7.Watch.exe` — 与主程序同目录，等价于 macOS「方舟助手_仅监听」

## 使用

1. 将整个 `publish` 文件夹复制到固定路径（勿在下载目录长期运行）。
2. **仅监听**：把 `NOX7.Watch.exe` 快捷方式放进「启动」文件夹，或任务计划程序登录时运行。已有 ChatGPT 不会补播；完整退出后再开才播。
3. **主动播放**：运行 `NOX7.Launcher.exe`（不带参数）。
4. 托盘图标「CODE X - BAILI」：播放开场、结束开场、隐藏壁纸、退出。

`windows.json` 可配置进程名与安装路径候选（默认已包含 `%LOCALAPPDATA%\Programs\ChatGPT\ChatGPT.exe`）。

## 开发自检

```powershell
dotnet run --project NOX7.Launcher -- --watch
```

需本机已安装 ChatGPT。构建时 `NOX7.Launcher.csproj` 会从 `启动器/工程/Media` 复制素材，无需单独维护一份 Media。