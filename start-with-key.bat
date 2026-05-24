
@echo off
chcp 65001
REM File-Chat 启动脚本 (带 API Key)
REM 请将下面的 sk-xxx 替换为你的 DeepSeek API Key

set DEEPSEEK_API_KEY=sk-...

REM Other config (uncomment to customize):
REM set DEEPSEEK_BASE_URL=https://api.deepseek.com
set MODEL=deepseek-v4-flash
REM set PORT=8880
REM set DATA_DIR=./data
REM set MAX_RETRIEVE=20
REM set SMALL_FILE_SIZE=15360

echo Starting file-chat server on http://localhost:8880 ...
file-chat.exe
pause