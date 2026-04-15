# =============================================================================
# Cypress 測試執行器 Dockerfile
# 使用 cypress/included 官方 image（含瀏覽器）
# =============================================================================
FROM cypress/included:13.10.0

# 設定工作目錄
WORKDIR /app

# 複製 package 設定
COPY package*.json ./

# 安裝依賴（ci 模式較快且版本鎖定）
RUN npm ci

# 複製所有測試相關檔案
COPY cypress.config.js ./
COPY cypress/ ./cypress/

# 建立輸出資料夾（避免 volume mount 時權限問題）
RUN mkdir -p allure-results cypress/screenshots cypress/videos

# 預設執行所有測試
CMD ["cypress", "run"]
