# CODE X — BAILI / NOX7 · v07

Unofficial, standalone macOS launch animation and desktop overlay inspired by the aesthetic of Rhine Lab. Not affiliated with OpenAI or Hypergryph.

## 内容 / Contents
- [启动器](启动器/README.md)：Swift 源码、媒体、构建与测试脚本。支持 Apple Silicon / macOS 14+。
- [音画工程](音画/README.md)：可编辑 After Effects 正片与待机工程、分层素材、正式音轨及导出工具。NOX7 为保留的创作标识。

## 下载 / Download

[GitHub Releases](https://github.com/qianqian466846954-creator/NOX7-launcher/releases) · [Install / GPT 操作说明](AGENTS.md)

下载 NOX7-v07-macOS.zip，解压后将两款 App 留在同一个长期存放目录。主程序可直接播放；只将「仅监听」助手加入系统登录项。程序为本地构建、ad-hoc 签名，未进行 Apple 公证；如 macOS 提示，请核验校验值与源码，按系统正常流程决定是否允许运行，不要关闭系统安全机制。

## 构建和使用
在「启动器/工程」运行 `bash build.sh "$HOME/Desktop/NOX7-build"`。目标目录必须尚不存在。构建生成主程序及仅监听助手。两者保持同目录；只需将助手添加为登录项。主程序可手动播放，官方客户端无须修改。

## 发布说明
这是与私人工作归档分离的公开候选。未包含私有核验日志、过往草稿、第三方参考录屏或原始参考音频。发布前请确认素材与品牌标志的再分发许可。两个 ProRes 母素材在 GitHub Release 中单独下载，下载后依照 AGENTS.md 放回正确的路径；校验见 Release-assets.sha256。

## Attribution / 素材出处

配音由 ElevenLabs（elevenlabs.io）生成，其他第三方出处及使用边界见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
