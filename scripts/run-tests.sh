#!/bin/sh
# =============================================================================
# run-tests.sh - 一鍵執行測試 + 產生報告 + 啟動報告伺服器
#
# 使用方式：
#   ./scripts/run-tests.sh                    # 本機執行
#   ./scripts/run-tests.sh --spec "auth/**"   # 指定測試檔
#   ENVIRONMENT=staging ./scripts/run-tests.sh
# =============================================================================

set -e  # 任何錯誤就停止

ENVIRONMENT=${ENVIRONMENT:-local}
SPEC=${1:-"cypress/e2e/**/*.cy.js"}
REPORT_PORT=${REPORT_PORT:-8080}

echo "========================================"
echo "  🚀 Cypress + Allure 測試流程啟動"
echo "  環境: ${ENVIRONMENT}"
echo "  規格: ${SPEC}"
echo "========================================"

# 步驟 1: 清理上次結果
echo ""
echo "🧹 清理上次測試資料..."
rm -rf allure-results/*

# 步驟 2: 執行 Cypress 測試
echo ""
echo "🧪 執行 Cypress 測試..."
npx cypress run \
  --spec "${SPEC}" \
  --env "ENVIRONMENT=${ENVIRONMENT}" \
  || true  # 測試失敗不中斷流程（仍需產生報告）

# 步驟 3: 複製歷史資料（保留趨勢圖）
if [ -d "allure-report/history" ]; then
  echo ""
  echo "📜 保存歷史趨勢資料..."
  cp -r allure-report/history allure-results/history
fi

# 步驟 4: 產生 Allure 報告
echo ""
echo "📊 產生 Allure 報告..."
npx allure generate allure-results --clean -o allure-report

echo ""
echo "========================================"
echo "  ✅ 測試完成！"
echo "  📂 報告位置: ./allure-report/index.html"
echo "  🌐 執行以下指令來查看報告："
echo "     docker-compose --profile serve up -d"
echo "     然後開啟 http://localhost:${REPORT_PORT}"
echo "========================================"
