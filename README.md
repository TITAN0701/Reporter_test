# 🧪 Cypress + Allure + Docker/Nginx 測試報告平台

> E2E 自動化測試框架，整合 Allure 視覺化報告，透過 Docker + Nginx 部署。

---

## 📁 專案結構

```
測試報告產出/
├── 📂 .github/
│   └── 📂 workflows/
│       └── ci.yml                  # GitHub Actions CI/CD 流程
│
├── 📂 cypress/
│   ├── 📂 e2e/                     # 測試規格檔
│   │   ├── homepage.cy.js          # 首頁測試
│   │   └── 📂 auth/
│   │       └── login.cy.js         # 登入測試
│   ├── 📂 fixtures/                # 測試資料
│   │   └── user.json
│   └── 📂 support/
│       ├── commands.js             # 自訂 Cypress 指令
│       └── e2e.js                  # 全域設定 / Allure 掛載
│
├── 📂 docker/
│   ├── 📂 nginx/
│   │   └── nginx.conf              # Nginx 報告伺服器設定
│   ├── 📂 cypress/
│   │   └── Dockerfile              # Cypress 測試執行 Image
│   └── 📂 allure/
│       └── Dockerfile              # Allure 報告產生 Image
│
├── 📂 scripts/
│   ├── run-tests.sh                # Linux/Mac 一鍵執行腳本
│   ├── run-tests.bat               # Windows 一鍵執行腳本
│   └── save-history.sh             # Allure 歷史趨勢保存腳本
│
├── allure-results/                 # 測試原始結果（git ignored）
├── allure-report/                  # 產生的 HTML 報告（git ignored）
│
├── cypress.config.js               # Cypress + Allure 設定
├── docker-compose.yml              # 本機 Docker 編排
├── docker-compose.ci.yml           # CI 環境覆寫設定
├── package.json
├── .env.example                    # 環境變數範本
└── .gitignore
```

---

## 🚀 快速開始

### 前置需求

| 工具 | 版本 |
|------|------|
| Node.js | >= 18 |
| Docker + Docker Compose | 最新版 |
| Java (本機產報告用) | >= 11 |

### 1️⃣ 安裝依賴

```bash
npm ci
```

### 2️⃣ 設定環境變數

```bash
cp .env.example .env
# 編輯 .env，填入 CYPRESS_BASE_URL
```

---

## 🧪 執行測試

### 本機開發（互動模式）

```bash
npm run cy:open
```

### 本機執行所有測試

```bash
# Windows
scripts\run-tests.bat

# Linux / Mac
chmod +x scripts/run-tests.sh
./scripts/run-tests.sh
```

### Docker 全流程一鍵執行

```bash
# 步驟 1：執行測試 + 產生報告
docker-compose --profile test up --abort-on-container-exit

# 步驟 2：啟動報告伺服器
docker-compose --profile serve up -d

# 瀏覽器開啟 http://localhost:8080
```

---

## 📊 Allure 報告

### 本機查看報告

```bash
# 產生報告
npm run allure:generate

# 開啟報告（需要安裝 Allure CLI）
npm run allure:open
```

### Docker 查看報告

```bash
# 啟動 Nginx 伺服器
docker-compose --profile serve up -d

# 開啟 http://localhost:8080
```

---

## 🔄 CI/CD 流程

GitHub Actions 流程（`.github/workflows/ci.yml`）：

```
Push / PR
   │
   ▼
[e2e-test job] ── Chrome ─┐
                           ├──→ allure-results artifact
[e2e-test job] ── Firefox ┘
   │
   ▼
[generate-report job]
   ├─ 合併所有 browser 的 results
   ├─ 產生 Allure HTML 報告
   ├─ 保存 history（趨勢圖用）
   └─ 部署到 GitHub Pages ✅
```

---

## ⚙️ 環境變數說明

| 變數名 | 預設值 | 說明 |
|--------|--------|------|
| `CYPRESS_BASE_URL` | `https://example.com` | 測試目標網址 |
| `ENVIRONMENT` | `local` | 環境標籤（顯示在報告中） |
| `REPORT_PORT` | `8080` | Nginx 對外 Port |

---

## 📝 撰寫測試最佳實踐

### Allure 標籤使用

```js
import { allure } from 'allure-cypress';

describe('購物車功能', () => {
  beforeEach(() => {
    allure.feature('購物車');        // 功能模組
    allure.story('加入商品');        // 使用者故事
    allure.owner('QA Team');         // 負責人
  });

  it('應能加入商品到購物車', () => {
    allure.severity('critical');     // 嚴重等級
    allure.description('驗證商品加入購物車功能');

    allure.step('開啟商品頁', () => {
      cy.visit('/products/1');
    });

    allure.step('點擊加入購物車', () => {
      cy.get('[data-cy="add-to-cart"]').click();
    });

    allure.step('確認購物車數量', () => {
      cy.get('[data-cy="cart-count"]').should('contain', '1');
    });
  });
});
```

### data-cy 屬性命名規範

```html
<!-- 使用 data-cy 屬性作為測試選擇器，避免耦合 CSS/class -->
<button data-cy="login-btn">登入</button>
<input data-cy="email-input" type="email" />
```

---

## 🐳 Docker 服務說明

| 服務 | Profile | 說明 |
|------|---------|------|
| `cypress` | `test` | 執行 E2E 測試，輸出 allure-results |
| `allure-generator` | `test` | 將 results 轉為 HTML 報告 |
| `nginx` | `serve` | 靜態報告伺服器（port 8080） |

---

## 🔧 常用指令速查

```bash
# 本機測試
npm run cy:open              # 開啟 Cypress GUI
npm run cy:run               # Headless 執行所有測試
npm run report:full          # 執行測試 + 產生報告

# Docker
docker-compose --profile test up   # 執行測試
docker-compose --profile serve up -d  # 啟動報告伺服器
docker-compose down                # 停止所有服務

# 清理
npm run clean                # 清除測試產出檔案
```
