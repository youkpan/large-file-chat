# File-Chat

> 基于长文本智能问答的 AI 文件对话系统

[![Go](https://img.shields.io/badge/Go-1.21+-00ADD8?logo=go)](https://go.dev/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## 简介

**File-Chat** 是一个 Go 语言开发的长文档智能问答系统，通过 OpenAI 兼容 API 无缝接入 NextChat 等前端。系统支持超大文件处理（30M Token），使用 DeepSeek AI 进行语义分片和智能检索。

### 核心特性

| 特性 | 说明 |
|------|------|
| 超大文件支持 | 单文件支持 30M Token，理论无上限 |
| 智能语义分片 | LLM 驱动的语义拆分，自动生成摘要与大纲 |
| 全局文件索引 | 所有对话共享全局索引，@all 可检索所有历史文件 |
| 多格式支持 | PDF、Word、Excel、PPT、TXT、Markdown 等通过 markitdown 自动转换 |
| 并行处理 | 文件间和大文件内均支持 20 并发并行分片 |
| OpenAI API 兼容 | 可直接接入 NextChat 等前端 |
| 流式响应 | SSE 转发 LLM 输出，实时返回 |
| 增量更新 | 文件变更时基于位置对齐的增量更新，避免全量重处理 |

## 快速开始

### 环境要求

- **操作系统**: Windows 7/10/11, Linux, macOS
- **Python**: 用于 markitdown 文档转换
- **DeepSeek API Key**: [免费注册获取](https://platform.deepseek.com/)

### 安装

```bash
# 1. 安装 markitdown
pip install markitdown

# 2. 克隆项目
git clone https://github.com/yourusername/file-chat.git
cd file-chat

# 3. 编译
cd file-chat && go build -o file-chat

# Windows 快捷编译
cd file-chat && build.bat
```

### 配置与运行

```bash
# 方式1：设置环境变量后运行
set DEEPSEEK_API_KEY=your-key-here
cd file-chat
./file-chat

# 方式2：使用启动脚本（Windows）
cd "ZY-File-Chat AI 文件对话"
启动AI文件对话_Run_.bat
```

### 前端配置

使用 NextChat 时，在设置页面配置：

| 配置项 | 值 |
|--------|-----|
| 模型服务商 | DeepSeek |
| 接口地址 | http://localhost:8880 |
| 接口密钥 | 你的 DeepSeek API Key |
| 模型 | deepseek-v4-flash 或 deepseek-v4-pro |
| 历史长度压缩阈值 | 300000 |
| 总结模型 | deepseek-v4-flash (DeepSeek) |

## 使用方法

### 对话中使用文件引用

```
# 分析单个文件
分析 @C:\Users\你的用户名\Documents\报告.pdf 的关键数据

# 分析整个项目
分析 @C:\Users\你的用户名\Documents\test 项目

# 跨文件检索
总结所有文档中的核心观点 @全部
```

### 配置文件

| 文件 | 说明 |
|------|------|
| `ignore_path.txt` | 跳过特定文件或路径（gitignore 格式） |
| `allowed_extensions.txt` | 限制 @文件夹 时处理的文件类型 |

### 支持的文件类型

**文本类**: .txt, .md, .markdown, .log, .rtf

**代码类**: .go, .py, .java, .js, .ts, .c, .cpp, .h, .rs, .php, .cs, .rb, .swift, .kt, .scala, .sh, .bat, .ps1

**配置类**: .json, .xml, .yaml, .yml, .toml, .ini, .cfg, .conf, .csv

**Web类**: .html, .htm, .css, .scss, .less, .sql

**Office文档**: .doc, .docx, .ppt, .pptx, .xls, .xlsx

**其他**: .pdf, .epub, .eml, .msg

## 系统架构

```
NextChat (前端) ──HTTP/SSE──▶ file-chat (Go 后端) ──HTTP/SSE──▶ DeepSeek API
                            │
                            ├── 全局文件索引（跨对话共享）
                            ├── LLM 语义分片（20 并发）
                            ├── 基于 hash 的文件存储（去重）
                            └── markitdown 文档转换
```

### 目录结构

```
file-chat/
├── main.go                 # HTTP server + 路由
├── config.go               # 配置加载
├── handler/                # API 处理层
│   ├── chat.go             # POST /v1/chat/completions
│   └── models.go           # GET /v1/models
├── service/                # 业务逻辑层
│   ├── chat.go             # 主流程编排
│   ├── chunker.go          # LLM 语义分片
│   ├── retriever.go        # 检索 + 上下文构建
│   ├── all_handler.go      # @全部 两级检索
│   └── ...
├── llm/                    # LLM 客户端
├── model/                  # 数据模型
└── store/                  # 存储层
```

## 环境变量

| 环境变量 | 默认值 | 说明 |
|---------|--------|------|
| `DEEPSEEK_API_KEY` | - | DeepSeek API 密钥（必填） |
| `DEEPSEEK_BASE_URL` | `https://api.deepseek.com` | API 地址 |
| `MODEL` | `deepseek-v4-flash` | 使用模型 |
| `PORT` | `8880` | HTTP 服务端口 |
| `DATA_DIR` | `./data` | 数据存储目录 |
| `MARKITDOWN_CMD` | `markitdown` | markitdown 命令路径 |
| `CHUNK_TOKENS` | `2000` | 默认 chunk token 数 |
| `MAX_RETRIEVE` | `20` | 最大检索 chunk 数 |
| `SMALL_FILE_SIZE` | `15360` | 15KB，小文件阈值 |

## 数据存储

```
data/
├── files.json                    # 全局文件注册表
├── files/{hash[:2]}/{hash[2:4]}/{name}/
│   ├── outline                   # Per-file 大纲
│   ├── summary.xml               # Per-file 摘要
│   ├── source                    # 转换后文本
│   └── chunks/                   # Chunk 文件
├── chats/{conversationID}/
│   └── chat-files.json           # 对话关联文件列表
└── global/
    └── global_outline            # 全局大纲（所有文件）
```

## API 接口

### POST /v1/chat/completions

OpenAI Chat Completion 兼容接口，支持流式响应。

**自定义 Header**:
- `X-Conversation-Id`: 对话 ID（可选，为空时自动生成）

### GET /v1/models

返回可用模型列表。

## 开发

```bash
# 运行测试
cd file-chat && go test ./...

# 交叉编译
GOOS=linux GOARCH=amd64 go build -o file-chat-linux
GOOS=windows GOARCH=amd64 go build -o file-chat.exe
GOOS=darwin GOARCH=amd64 go build -o file-chat-mac
```

## 文档

- [产品需求文档 (PRD)](wiki2/PRD-file-chat.md)
- [技术架构](wiki2/Architecture-file-chat.md)
- [使用说明 (HTML)](ZY-File-Chat%20AI%20文件对话/使用说明.html)

## 常见问题

**Q: 浏览器打不开？**
A: 手动访问 http://localhost:8880

**Q: 提示 "markitdown not found"？**
A: 运行 `pip install markitdown`

**Q: 如何更换 API Key？**
A: 修改启动脚本中的 `DEEPSEEK_API_KEY` 变量

**Q: 删除 data 目录会丢失对话记录吗？**
A: 不会，对话记录存储在浏览器本地

## 许可证

MIT License

---

**展映 File-Chat** | 基于 DeepSeek AI 驱动的智能文件对话系统
