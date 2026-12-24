# 方舟启动器 · 音画定稿

[正片工程](正片/工程/CODEX_BAILI_v04.aep)　[待机工程](待机/工程/Flow.aep)　[4K 正片](正片/成片/CODEX_BAILI_v04_4K.mp4)　[ProRes 422 母版](正片/成片/CODEX_BAILI_v04_4K_ProRes422.mov)

完整保留本目录。两份 AE 工程共用正片目录里的 56 个外部文件。待机单独移走会丢失原稿和眼部序列。在另一台 Mac 打开时，如 AE 提示离线，按 [依赖清单](依赖核验/AE实际依赖.csv) 在正片目录定位素材。

## NOX 身份更新

定稿仍沿用原有文件名。ID 文字为 `ID CONFIRMED : NOX`。欢迎区为 `WELCOME HOME` 和 `NOX  /  LXXVII`，编号不发音。第二行沿用 Helvetica Neue Bold。按确认的手排图映射，保留左侧稍多的留白。4K 下相对上行左、右各内收 18.31 和 11.05 像素。正反文字可在 UI • 05 中逐字编辑。UI/ui.jsx 的 optical 函数同步更新两层字形及扫黑遮罩。

声音工程/Voice/NOX 中两段已确认录音直接进入原配音轨。4.870–8.285 秒为整段 ID 和一次提示音，16.550–19.000 秒为欢迎语。只裁去片尾近静音，头尾各做 2 和 5 毫秒淡化。原始上游 Edits 中 02、03、07 由 render.py 跳过，使用正片/工程/nox.py 写入新录音。Cues 中这三行保留运行时语音窗口，音源标为 NOX-1 和 NOX-2。已具备正式三轨时，可在工作副本直接运行正片/工程/nox.py 重建配音和总混。

## 开工程

- 使用 After Effects 27.0.1，8 bpc。字体为 Helvetica Neue Regular、Bold。复开时未发生字体替换。四个原生效果为高斯模糊、梯度渐变、填充、置换图。未发现第三方效果依赖。已保存工程可直接编辑，构建脚本用于从头复建。
- 正片共 21 个合成。选择 00 CODEX · BAILI，3840 × 2160，30 fps，25 秒。01 统一定位，02 线稿，03 眼部及虹膜，04 发丝，Paper 双螺旋，UI 负责打字、标志及欢迎组。原稿位于正片/原稿/4K白璃.JPG。Lid、Lash 均为 920 × 760，000–025 各 26 张 PNG，序列按 30 fps 解读。
- 待机共 28 个合成。选用 WaitPlate、LogoFlow、IDLE_02_Portrait_ALPHA、PairFlow 和 DNAPlate。此工程保留了主合成作结构参考，其动画参数已专用于待机。不要用它覆盖正片。旧版 IDLE_01_Clean_Loop 为 6 秒参考，v07 使用待机/交付/idle.mp4。
- 两份工程都直接引用正片/音频下的音效 01_SFX、配乐 02_BGM_25s、配音 03_VO。三轨从 0 秒对齐，音效和人声 19 秒，0 dB。配乐 25 秒，线性增益 1.15，约 +1.214 dB。Mix_25s.wav 为独立审听总混，不叠入 AE。均为 48 kHz、24 位、双声道。七句分为八段，Permission 和 authorized 分开定位，详见 [Cues.csv](声音工程/Cues.csv) 及 Voice/Edits.csv。保留正式 NOX 配音与重建所需的已剪辑音段、处理、空间声及制作素材。

## 交接与导出

正片末帧 F749。v07 使用一次性 SFX、VO 和独立的声音工程/Wait/Wait_121.wav，配乐在 F485 即 776000 样本处起播，切至待机时已播放 424000 样本。循环区间为 [380826,1904132)，不随视觉循环重启。正片混音最后半秒的淡出仅供单独审看。

待机 AE 以 30 fps 采样 180 帧。封装时保留画面并调整为 121/4 fps，180 帧正好占 720/121 秒。运行时 1 倍速，12 拍一圈。每圈采样数按 34560000/121 计算。以累计音频样本 N 计算角度表位置，先对 (N−424000)×121 取模 34560000，再除 48000。对 [timing-flow.json](待机/交付/timing-flow.json) 中 721 项顺时针角度做线性插值，末项为 360°。正片 F745–749 已在 540° 停稳。首个鼓峰在等待开始后 127.521 ms。虹膜三层在待机 F0 为 18.3419°、101.6581°、251.6838°，每圈分别 +360°、−360°、+720°。F82–85 遮光，F83–84 完全闭眼。

- idle.mp4 包含无字人物和纸底。paper.png、dna.png、type.png 为全幅。seal.png 以 420 × 420 显示，左上 (75,837)，中心 (285,1047)，坐标原点左上。DNA 仅淡出背景，动态版 dna.mov 为 48 帧，192/121 秒。印刷文字及人物不跟随淡出。
- 独立透明素材 portrait.mov、seal.mov 和 dna.mov 采用 ProRes 4444。PairFlow 可重新导出人物加标志的组合备选，避免与独立素材重复占用约 959 MB。启动器侧压缩的同名 portrait.mov 与这里的 4K 母素材用途不同，两者均需保留。

## 复建顺序

**请在工作副本中操作。** 重建脚本会写入同名文件，部分脚本会拒绝覆盖。定稿目录作为只读来源。启动器运行与打开 AE 无需安装 Python 工具。

1. 需要重混时，在声音工程目录创建 Stems 输出目录。先创建 Stems 目录，使用已保留的正式剪辑素材执行 render.py、check.py。私人旧配音源及其前期剪辑步骤不随公开版分发。render.py 生成 19 秒工作分轨及审听文件，随后在正片目录执行工程/score.py 生成正式分轨和总混。BGM、Wait、SFX 各自的 build.py 在各自目录执行。依赖 Python 3、NumPy、SciPy、FFmpeg、praat-parselmouth 0.4.7，音视频处理还使用 PyAV。声音工程内原始 README 讲述的是 19 秒上游中间步骤，最终参数以本说明为准。
2. 正片/工程/build.jsx 是完整脚本。在空白 AE 项目及无同名输出的新目录中运行，使用 silhouette.json、beats.json、线稿/lines.json、眼部/eyes.json、眼部/eyes.jsx、UI/ui.jsx 及上述素材。inc 为源片段，已内联。需要从源重建时，在正片目录运行工程/matte.py，在线稿目录运行 trace_baili.py，眼部目录执行 sh inspect/export。眼部另需 Swift、C++17、macOS 图像框架和 inspect/eye.png。遮罩脚本另需 OpenCV。导出正片时使用高品质模板和核对/encode.py main，跳过旧 6 秒待机导出。
3. 待机导出在待机目录执行 zsh 工程/renderflow.sh WaitPlate DNAPlate LogoFlow IDLE_02_Portrait_ALPHA PairFlow，再用 python3 工程/encode.py 后接相同合成名。可按需省略 PairFlow。脚本按本机 AE 2027 中文模板导出，正式封装保留 Alpha。只需替换节拍时，工程/beats.py 及工程/flow.py 可重新生成曲线。要从头构建待机，先复制工作正片工程为待机/工程/source.aep，再按 plates.jsx、idle.jsx、dna.jsx、flow.jsx 的顺序处理，Wait.aep 为期间生成的中间工程。保存 PNG 时注意 AE 的预乘样本。工程/alpha.py 将核验目录中的原始截图转换成直通 Alpha，需 Pillow。

## 依赖

[公开版 AE 素材清单](依赖核验/AE实际依赖.csv)记录 56 个外部素材及 SHA-256。
