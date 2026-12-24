# 自定义 ID｜文字、配音与安装
> 以下是 NOX7 v0.7 的定稿结构。请在完整的项目副本上进行修改，不要覆盖已运行的正式版本。只使用和分享自己有权使用的配音。
>
> 如果只是安装原版，下载 Release 中的 NOX7-v07-macOS.zip 就够了，不需要 AE。

## 1. 制作自定义语音

本项目定稿语音使用 [ElevenLabs](https://elevenlabs.io/) 制作，后期进行剪辑、电子音色处理和混音。你可以在 ElevenLabs 的 Text to Speech 中选择有授权的英语音色，或使用自己的合法录音 / TTS；不需要原作者的账号或 API Key。

分别生成两段（用你想要的名字替换 YOUR ID）：

- `ID confirmed: YOUR ID.`，保留一次确认提示音，完整片段需适应 4.870–8.285 秒（3.415 秒）。
- `Welcome home, YOUR ID.`，欢迎片段需适应 16.550–19.000 秒（2.450 秒）。欢迎画面中的数字/装饰编号不必念出来。

定稿工程保留两段现用 MP3：
```
音画/声音工程/Voice/NOX/ID-confirmed-Nox-chime.mp3
音画/声音工程/Voice/NOX/Welcome-home-Nox-full-take.mp3
```
先备份原文件，再将你剪辑好的新语音分别放到原文件名。第一段是完整的 ID 确认区段，包含一次提示音；如果用新的干声，按原段位置保留、移动或替换这一提示音，不要额外重复叠加。同样的文件名只是工程路径，语音内容可以换成自己的 ID。

配音最终为 48 kHz、24-bit PCM、双声道 WAV，19.000 秒（912000 采样帧）。将两段语音控制在原窗口，短的补静音，长的重新剪辑或适当调整语速。nox.py 会解码重采样、检查窗口长度和越界尾音，再在头尾做很短的淡化；不要通过关闭检查强行塞入过长语音。

## 2. 只改配音，不改画面

在保留正片已有三条音轨的工程副本内，用 Python 3（安装 NumPy 与 PyAV）执行：

```bash
cd 音画/正片/工程
python3 nox.py
```

该脚本只替换正片/音频/03_VO.wav 的两段采样窗口，并重建 Mix_25s.wav 供审听。它不会自动把新配音打包进现有 .app，也不会替换 AE 的文字。配音和画面本来是分轨、分层的。

把新 03_VO.wav 同步到 `启动器/工程/Media/03_VO.wav`。如果 ID 文案改变，将 `音画/声音工程/Cues.csv` 和 `启动器/工程/交付/Cues.csv` 中相应文字标签同步；如调用声音工程的 render.py 重新制作，还要同步修改 nox.py 中 update() 内的名称文案，避免重新生成旧标签。保留既有采样索引、7 个语音跳过窗口、25 秒开场和等待配乐入点。运行时使用独立 VO/SFX 轨，intro.mp4 的内置音轨被静音。

## 3. 同时改画面上的 ID / 欢迎文字

打开 `音画/正片/工程/CODEX_BAILI_v04.aep`，修改对应 UI 合成中的 ID 文案 `ID CONFIRMED : NOX`，以及 Welcome home 合成 `UI • 05` 中的二行身份文字 `NOX  /  LXXVII`。黑色与白色反相层必须一致；若替换成其他长度或字形，重新核对遮罩、字距和左右边界。保留上方 WELCOME HOME 及打字时间点。

若使用脚本重建，相关定义在 `音画/正片/UI/ui.jsx`。其中 optical() 和 letterConfig 是针对 NOX / LXXVII 手排的逐字参数，不应仅替换字符串后直接运行；请按新 ID 重新推导几何并检查所有正反文字及遮罩。

同样同步 `音画/待机/工程/Flow.aep` 内待机欢迎文字层。重新导出正片 3840×2160、30 fps、25 秒 MP4，并根据原待机导出方法重出受影响的 type.png/欢迎文字层。将新版 MP4 同步到 `启动器/工程/Media/intro.mp4`，受影响的待机文字素材同步到同一 Media 目录。若文字版式改变了保留遮罩，核查或重建 hold.png。未受影响的 idle.mp4、paper、dna、seal、portrait.mov 及配乐可保持原版。详细的 AE 导出/封装方法参见 [音画 README](音画/README.md)。

## 4. 重新构建自己的启动器

在工作副本中重新计算被修改的 Media 文件及 Cues.csv 的 SHA-256，逐条更新 `启动器/工程/Assets.sha256`。如修改过 AE 源资产，对应更新工作副本的依赖核验清单，不覆盖原发布版的校验值。

```bash
cd 启动器/工程
python3 Tools/Check.py
shasum -a 256 -c Assets.sha256
bash build.sh "$HOME/Desktop/NOX7-custom-build"
```

构建输出目录必须尚不存在。运行生成的主程序试播，验证自定义 ID、欢迎语、ENTER 交接和待机画面，确认无误再替换原使用版本。两个 App 始终放在同一目录；若要登录时启动，仅添加监听助手。无需修改官方 ChatGPT 客户端，无需关闭 macOS 安全机制。其它设置参见 [AGENTS](AGENTS.md)。
