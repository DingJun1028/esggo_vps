#!/bin/bash
# OpenCode + Hermes 雙向整合腳本
# Bidirectional Integration Script for OpenCode + Hermes

# 設定環境變數
export NOUS_API_KEY=$(cat "$TEMP/nous_token.txt" 2>/dev/null)
export OPENCODE_CONFIG="$HOME/.config/opencode/opencode.json"

# 函數：使用 OpenCode 執行任務
opencode_run() {
    local task="$1"
    local workdir="${2:-.}"
    echo "🤖 OpenCode: $task"
    cd "$workdir" && opencode run "$task"
}

# 函數：使用 Hermes 執行任務
hermes_run() {
    local task="$1"
    local workdir="${2:-.}"
    echo "🐝 Hermes: $task"
    cd "$workdir" && hermes -z "$task" --cli
}

# 函數：同步 MCP 伺服器
sync_mcp() {
    echo "🔄 同步 MCP 伺服器..."
    
    # Hermes MCP 列表
    echo "Hermes MCP 伺服器："
    hermes mcp list 2>/dev/null
    
    echo ""
    
    # OpenCode MCP 列表
    echo "OpenCode MCP 伺服器："
    opencode mcp list 2>/dev/null
}

# 函數：驗證整合
verify_integration() {
    echo "✅ 驗證雙向整合..."
    
    # 檢查 OpenCode
    if command -v opencode &> /dev/null; then
        echo "  ✓ OpenCode 已安裝: $(opencode --version)"
    else
        echo "  ✗ OpenCode 未安裝"
        return 1
    fi
    
    # 檢查 Hermes
    if command -v hermes &> /dev/null; then
        echo "  ✓ Hermes 已安裝: $(hermes --version 2>/dev/null | head -1)"
    else
        echo "  ✗ Hermes 未安裝"
        return 1
    fi
    
    # 檢查 Nous API Key
    if [ -n "$NOUS_API_KEY" ]; then
        echo "  ✓ Nous API Key 已設定"
    else
        echo "  ✗ Nous API Key 未設定"
        return 1
    fi
    
    # 檢查 OpenCode 配置
    if [ -f "$OPENCODE_CONFIG" ]; then
        echo "  ✓ OpenCode 配置存在: $OPENCODE_CONFIG"
    else
        echo "  ✗ OpenCode 配置不存在"
        return 1
    fi
    
    # 檢查 MCP 伺服器
    echo ""
    echo "  MCP 伺服器狀態："
    sync_mcp
    
    echo ""
    echo "🎉 雙向整合驗證完成！"
}

# 函數：執行任務（自動選擇工具）
run_task() {
    local task="$1"
    local tool="${2:-auto}"
    local workdir="${3:-.}"
    
    case "$tool" in
        opencode)
            opencode_run "$task" "$workdir"
            ;;
        hermes)
            hermes_run "$task" "$workdir"
            ;;
        auto|*)
            # 自動選擇：程式碼分析使用 OpenCode，複雜任務使用 Hermes
            if echo "$task" | grep -qiE "分析|檢查|列出|閱讀|修改|編輯|重構|測試|建置"; then
                opencode_run "$task" "$workdir"
            else
                hermes_run "$task" "$workdir"
            fi
            ;;
    esac
}

# 主程式
case "$1" in
    run)
        run_task "$2" "$3" "$4"
        ;;
    sync)
        sync_mcp
        ;;
    verify)
        verify_integration
        ;;
    opencode)
        opencode_run "$2" "$3"
        ;;
    hermes)
        hermes_run "$2" "$3"
        ;;
    *)
        echo "使用方法: $0 {run|sync|verify|opencode|hermes} [任務] [工具] [工作目錄]"
        echo ""
        echo "命令:"
        echo "  run <task> [tool] [workdir]  - 執行任務 (自動選擇工具或指定)"
        echo "  sync                        - 同步 MCP 伺服器列表"
        echo "  verify                      - 驗證整合狀態"
        echo "  opencode <task> [workdir]   - 使用 OpenCode 執行"
        echo "  hermes <task> [workdir]     - 使用 Hermes 執行"
        ;;
esac
