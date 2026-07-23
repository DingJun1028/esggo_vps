# OpenCode + Hermes 雙向整合指南

> **版本**：2026-07-23  
> **狀態**：✅ 整合完成  
> **適用對象**：所有在 ESGGO 生態系統中使用 OpenCode 和 Hermes 的開發者

---

## 整合概述

本指南說明如何在 OpenCode 和 Hermes 之間建立雙向整合，實現：

1. **Hermes → OpenCode**：Hermes 可以委派任務給 OpenCode 執行
2. **OpenCode → Hermes**：OpenCode 可以使用 Hermes 的 MCP 伺服器提供的工具
3. **共享 MCP 伺服器**：兩個平台共享相同的 MCP 伺服器配置

---

## 1. OpenCode 配置

### 安裝

```bash
npm install -g opencode-ai
```

### Nous 提供商配置

**配置文件**：`~/.config/opencode/opencode.json`

```json
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "nous": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Nous Research",
      "options": {
        "baseURL": "https://inference-api.nousresearch.com/v1",
        "apiKey": "{env:NOUS_API_KEY}"
      },
      "models": {
        "poolside/laguna-s-2.1:free": {
          "name": "Laguna S 2.1 (Free)",
          "limit": {
            "context": 262144,
            "output": 8192
          }
        }
      }
    }
  },
  "model": "nous/poolside/laguna-s-2.1:free",
  "mcp": {
    "my-server": {
      "type": "local",
      "command": [
        "npx",
        "-y",
        "@modelcontextprotocol/server-filesystem",
        "/c/Project/esggo-learning-center"
      ]
    },
    "shared-url-mcp": {
      "type": "local",
      "command": [
        "node",
        "/c/Users/dingj/shared_url_mcp/dist/index.js"
      ]
    }
  }
}
```

### 環境變數

```bash
export NOUS_API_KEY=<從 Hermes auth.json 提取的 access_token>
```

**提取方法**：
```bash
python3 -c "
import json, os
path = os.path.join(os.environ['USERPROFILE'], 'AppData', 'Local', 'hermes', 'profiles', 'oa-team', 'auth.json')
with open(path, 'r') as f:
    data = json.load(f)
print(data['providers']['nous']['access_token'])
"
```

### 驗證

```bash
opencode models nous  # 應顯示 nous/poolside/laguna-s-2.1:free
opencode models       # 應包含 nous/poolside/laguna-s-2.1:free
opencode mcp list     # 應顯示已配置的 MCP 伺服器
```

---

## 2. Hermes 配置

### MCP 伺服器

Hermes 已經配置了以下 MCP 伺服器：

```bash
hermes mcp list
```

**已配置的伺服器**：
- `my-server` - 文件系統 MCP 伺服器
- `shared-url-mcp` - 共享 URL 讀取 MCP 伺服器

### Hermes 作為 MCP 伺服器

Hermes 可以暴露自己的對話功能為 MCP 伺服器，供 OpenCode 使用：

```bash
hermes mcp serve
```

這會啟動 Hermes 作為 MCP 伺服器，允許其他 MCP 客戶端（如 OpenCode）使用 Hermes 的對話功能。

---

## 3. 雙向整合腳本

**位置**：`C:\Project\ESGGO VPS\scripts\opencode-hermes-integration.sh`

### 使用方法

```bash
# 驗證整合狀態
./opencode-hermes-integration.sh verify

# 同步 MCP 伺服器列表
./opencode-hermes-integration.sh sync

# 執行任務（自動選擇工具）
./opencode-hermes-integration.sh run "請分析 src/ 目錄" auto /c/Project/esggo-learning-center

# 使用 OpenCode 執行
./opencode-hermes-integration.sh opencode "請列出主要檔案" /c/Project/esggo-learning-center

# 使用 Hermes 執行
./opencode-hermes-integration.sh hermes "請分析專案架構" /c/Project/esggo-learning-center
```

### 自動工具選擇邏輯

| 任務類型 | 選擇工具 | 理由 |
|----------|----------|------|
| 分析、檢查、列出、閱讀、修改、編輯、重構、測試、建置 | OpenCode | 更適合程式碼分析和編輯 |
| 複雜推理、多步驟任務、協作 | Hermes | 更強大的推理和協作能力 |

---

## 4. 共享 MCP 伺服器

### my-server (文件系統)

- **用途**：提供文件系統訪問功能
- **配置**：`npx -y @modelcontextprotocol/server-filesystem /c/Project/esggo-learning-center`
- **適用項目**：esggo-learning-center

### shared-url-mcp (共享 URL)

- **用途**：讀取共享對話連結並存成 Markdown
- **配置**：`node /c/Users/dingj/shared_url_mcp/dist/index.js`
- **功能**：
  - `read_shared_link` - 讀取共享對話連結
  - `inspect_shared_link` - 檢查連結資訊

---

## 5. 使用場景

### 場景 1：程式碼分析

```bash
# 使用 OpenCode 分析程式碼
opencode run "請分析 src/App.jsx 的主要組件結構"

# 使用 Hermes 進行更深入的推理
hermes -z "請分析這個專案的架構決策，特別是 i18n 和 Firebase 的整合方式" --cli
```

### 場景 2：部署與運維

```bash
# 使用 Hermes 執行複雜的部署任務
hermes -z "請檢查 ESGGO VPS 的部署狀態，並確保所有服務正常運行" --cli

# 使用 OpenCode 進行快速的檔案編輯
opencode run "請在 AGENTS.md 中添加 OpenCode 整合說明"
```

### 場景 3：協同工作

```bash
# Hermes 委派給 OpenCode 執行程式碼分析
# 然後 Hermes 根據分析結果進行更高層次的推理
```

---

## 6. 故障排除

### MCP 伺服器連接失敗

**問題**：OpenCode 顯示 MCP 伺服器連接失敗

**解決**：
1. 檢查路徑格式是否正確（使用 POSIX 路徑如 `/c/Project/...`）
2. 確保 MCP 伺服器可以正常運行
3. 檢查防火牆或代理設置

### Nous API Key 未設定

**問題**：OpenCode 無法使用 Nous 提供商

**解決**：
```bash
export NOUS_API_KEY=$(python3 -c "
import json, os
path = os.path.join(os.environ['USERPROFILE'], 'AppData', 'Local', 'hermes', 'profiles', 'oa-team', 'auth.json')
with open(path, 'r') as f:
    data = json.load(f)
print(data['providers']['nous']['access_token'])
")
```

### 驗證整合

```bash
# 運行整合驗證
./opencode-hermes-integration.sh verify
```

---

## 7. 最佳實踐

1. **共享配置**：兩個平台使用相同的 MCP 伺服器配置，確保工具可用性一致
2. **環境變數**：將 `NOUS_API_KEY` 添加到 `~/.bashrc` 和 `~/.bash_profile` 進行持久化
3. **任務委派**：將程式碼分析和編輯任勑委派給 OpenCode，將複雜推理和協作任務委派給 Hermes
4. **驗證**：在每次使用前運行 `verify` 命令確認整合狀態
5. **同步**：定期運行 `sync` 命令同步 MCP 伺服器列表

---

*Generated on: 2026-07-23*  
*Team: 萬能蜂群 (Omni-Bee Colony)*  
*Status: 雙向整合完成*
