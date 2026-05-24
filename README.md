# File-Chat

> AI-Powered Long-Document Intelligent Q&A System

[![Go](https://img.shields.io/badge/Go-1.21+-00ADD8?logo=go)](https://go.dev/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## Overview

**File-Chat** is a long-document intelligent Q&A system built with Go, providing an OpenAI-compatible API for seamless integration with chat frontends like NextChat. The system supports ultra-large file processing (30M tokens) using DeepSeek AI for semantic chunking and intelligent retrieval.

### Key Features

| Feature | Description |
|---------|-------------|
| Ultra-Large File Support | Single file up to 30M tokens, theoretically unlimited |
| Intelligent Semantic Chunking | LLM-driven semantic splitting with auto-generated summaries and outlines |
| Global File Index | All conversations share global index, @all retrieves all historical files |
| Multi-Format Support | PDF, Word, Excel, PPT, TXT, Markdown via markitdown conversion |
| Parallel Processing | 20 concurrent workers for both inter-file and intra-file processing |
| OpenAI API Compatible | Direct integration with NextChat and other frontends |
| Streaming Response | SSE forwarding of LLM output in real-time |
| Incremental Updates | Position-aligned incremental updates for file changes |

## Quick Start

### Requirements

- **OS**: Windows 7/10/11, Linux, macOS
- **Python**: For markitdown document conversion
- **DeepSeek API Key**: [Free registration](https://platform.deepseek.com/)

### Installation

```bash
# 1. Install markitdown
pip install markitdown

# 2. Clone the repository
git clone https://github.com/yourusername/file-chat.git
cd file-chat

# 3. Build
cd file-chat && go build -o file-chat

# Windows quick build
cd file-chat && build.bat
```

### Configuration & Run

```bash
# Method 1: Set environment variable
export DEEPSEEK_API_KEY=your-key-here
cd file-chat
./file-chat

# Method 2: Use startup script (Windows)
cd "ZY-File-Chat AI 文件对话"
启动AI文件对话_Run_.bat
```

### Frontend Configuration

Configure NextChat settings:

| Setting | Value |
|---------|-------|
| Model Provider | DeepSeek |
| API Endpoint | http://localhost:8880 |
| API Key | Your DeepSeek API Key |
| Model | deepseek-v4-flash or deepseek-v4-pro |
| Context Length Compression Threshold | 300000 |
| Summary Model | deepseek-v4-flash (DeepSeek) |

## Usage

### File References in Chat

```
# Analyze single file
Analyze key data in @C:\Users\YourName\Documents\report.pdf

# Analyze entire project
Analyze @C:\Users\YourName\Documents\test project

# Cross-file retrieval
Summarize key points from all documents @all
```

### Configuration Files

| File | Description |
|------|-------------|
| `ignore_path.txt` | Skip specific files or paths (gitignore format) |
| `allowed_extensions.txt` | Limit file types processed with @folder |

### Supported File Types

**Text**: .txt, .md, .markdown, .log, .rtf

**Code**: .go, .py, .java, .js, .ts, .c, .cpp, .h, .rs, .php, .cs, .rb, .swift, .kt, .scala, .sh, .bat, .ps1

**Config**: .json, .xml, .yaml, .yml, .toml, .ini, .cfg, .conf, .csv

**Web**: .html, .htm, .css, .scss, .less, .sql

**Office**: .doc, .docx, .ppt, .pptx, .xls, .xlsx

**Other**: .pdf, .epub, .eml, .msg

## Architecture

```
NextChat (Frontend) ──HTTP/SSE──▶ file-chat (Go Backend) ──HTTP/SSE──▶ DeepSeek API
                            │
                            ├── Global file index (shared across conversations)
                            ├── LLM semantic chunking (20 concurrent)
                            ├── Hash-based file storage (deduplication)
                            └── markitdown document conversion
```

### Directory Structure

```
file-chat/
├── main.go                 # HTTP server + routing
├── config.go               # Configuration loading
├── handler/                # API handler layer
│   ├── chat.go             # POST /v1/chat/completions
│   └── models.go           # GET /v1/models
├── service/                # Business logic layer
│   ├── chat.go             # Main orchestration
│   ├── chunker.go          # LLM semantic chunking
│   ├── retriever.go        # Retrieval + context building
│   ├── all_handler.go      # @all two-level retrieval
│   └── ...
├── llm/                    # LLM client
├── model/                  # Data models
└── store/                  # Storage layer
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DEEPSEEK_API_KEY` | - | DeepSeek API key (required) |
| `DEEPSEEK_BASE_URL` | `https://api.deepseek.com` | API endpoint |
| `MODEL` | `deepseek-v4-flash` | Model to use |
| `PORT` | `8880` | HTTP server port |
| `DATA_DIR` | `./data` | Data storage directory |
| `MARKITDOWN_CMD` | `markitdown` | markitdown command path |
| `CHUNK_TOKENS` | `2000` | Default chunk token count |
| `MAX_RETRIEVE` | `20` | Max retrieval chunk count |
| `SMALL_FILE_SIZE` | `15360` | 15KB, small file threshold |

## Data Storage

```
data/
├── files.json                    # Global file registry
├── files/{hash[:2]}/{hash[2:4]}/{name}/
│   ├── outline                   # Per-file outline
│   ├── summary.xml               # Per-file summary
│   ├── source                    # Converted text
│   └── chunks/                   # Chunk files
├── chats/{conversationID}/
│   └── chat-files.json           # Conversation file associations
└── global/
    └── global_outline            # Global outline (all files)
```

## API Endpoints

### POST /v1/chat/completions

OpenAI Chat Completion compatible endpoint with streaming support.

**Custom Headers**:
- `X-Conversation-Id`: Conversation ID (optional, auto-generated if empty)

### GET /v1/models

Returns available model list.

## Development

```bash
# Run tests
cd file-chat && go test ./...

# Cross-compile
GOOS=linux GOARCH=amd64 go build -o file-chat-linux
GOOS=windows GOARCH=amd64 go build -o file-chat.exe
GOOS=darwin GOARCH=amd64 go build -o file-chat-mac
```

## Documentation

- [Product Requirements Document (PRD)](wiki2/PRD-file-chat.md)
- [Technical Architecture](wiki2/Architecture-file-chat.md)
- [User Manual (HTML)](ZY-File-Chat%20AI%20文件对话/使用说明.html)

## FAQ

**Q: Browser won't open?**
A: Manually visit http://localhost:8880

**Q: "markitdown not found" error?**
A: Run `pip install markitdown`

**Q: How to change API Key?**
A: Modify the `DEEPSEEK_API_KEY` variable in the startup script

**Q: Will deleting data directory lose conversation history?**
A: No, conversation history is stored in browser local storage

## License

MIT License

---

**ZY-File-Chat** | AI-Powered Intelligent File Q&A System driven by DeepSeek AI
