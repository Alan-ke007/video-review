# video_review 视频审片工具

macOS 上用于「抽取视频关键帧 + 把语音转成文字字幕」的小工具集，方便对微信视频等素材做审片与转写。

## 项目简介

一个面向 macOS 的轻量级视频审片辅助工具集：用 Swift + AVFoundation 从视频中抽取关键帧用于逐帧审阅，并用系统 Speech 框架或 [faster-whisper](https://github.com/SYSTRAN/faster-whisper) 把音频转写成带时间轴的文字字幕。

## 功能 / 文件说明

| 文件 | 用途 |
| --- | --- |
| `extract_frames.swift` | 用 AVFoundation 从指定视频抽取 12 帧关键帧，保存为 PNG 到 `frames/`，便于人工审片。 |
| `transcribe_audio.swift` | 用 macOS 系统 Speech 框架（需授权）把 `audio/source_audio.m4a` 转写为 `audio/transcript.txt`。 |
| `transcribe_audio` | 由 `transcribe_audio.swift` 编译生成的无后缀可执行文件（**编译产物，已被 .gitignore 排除，不会入库**）。 |
| `transcribe_faster_whisper.py` | 用 faster-whisper 把 `audio/source_audio.m4a` 转写为带时间轴的字幕 `audio/transcript_faster_whisper.txt`。 |
| `SpeechTranscriberInfo.plist` | 语音转写相关配置 / 信息描述文件。 |
| `audio/` | 存放源音频 `source_audio.m4a` 及转写输出字幕（示例输入）。 |
| `frames/`、`qlframes/`、`segment_frames/`、`segments/` | 抽帧 / 分段的辅助输出目录。 |
| `module-cache/` | Xcode Swift 模块编译缓存（**纯构建产物，已被 .gitignore 排除，不会入库**）。 |

## 使用方式

### 1. 抽取视频关键帧（Swift）

```bash
# 编译抽帧脚本
swiftc extract_frames.swift -o extract_frames

# 运行（输出 PNG 到 frames/）
./extract_frames
```

> 脚本中视频输入路径与输出目录为硬编码的绝对路径，请按实际素材修改 `extract_frames.swift` 顶部的 `input` / `outputDir`。

### 2. 语音转写

系统 Speech 框架方式（macOS 原生，需先在系统设置中授权语音识别）：

```bash
swiftc transcribe_audio.swift -o transcribe_audio
./transcribe_audio
```

faster-whisper 方式（推荐，质量更好、支持时间轴）：

```bash
# 需自备 Python 环境并安装 faster-whisper
pip install faster-whisper

python transcribe_faster_whisper.py
# 输出：audio/transcript_faster_whisper.txt
```

> 示例输入音频为 `audio/source_audio.m4a`，可在脚本中替换为自己的文件。

## 目录结构

```
video_review/
├── extract_frames.swift             # 抽帧脚本（Swift/AVFoundation）
├── transcribe_audio.swift           # 系统 Speech 转写脚本
├── transcribe_audio                 # 编译产物（已忽略，不入库）
├── transcribe_faster_whisper.py     # faster-whisper 转写脚本
├── SpeechTranscriberInfo.plist      # 转写配置
├── audio/                           # 源音频与字幕输出
│   └── source_audio.m4a             # 示例输入音频
├── frames/                          # 抽帧输出
├── qlframes/
├── segment_frames/
├── segments/
├── module-cache/                    # 编译缓存（已忽略，不入库）
├── .gitignore
└── README.md
```

## 注意事项

- **`module-cache/`** 是 Xcode / Swift 的模块编译缓存，纯构建产物、体积巨大，**已在 `.gitignore` 中排除，不会提交到仓库**。本地误删也可由编译器自动重建。
- **`transcribe_audio`** 是无后缀的编译产物可执行文件，同样已在 `.gitignore` 中排除。
- 转写前请**自行配置好环境**：
  - 系统 Speech 方式需在 macOS「系统设置 → 隐私与安全性 → 语音识别」中授权；
  - faster-whisper 方式需自行安装 Python 与 `faster-whisper`（`pip install faster-whisper`）。
- 源码中的输入 / 输出路径为作者本机绝对路径，迁移使用时请按需修改。
