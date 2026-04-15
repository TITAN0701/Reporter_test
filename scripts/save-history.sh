#!/bin/sh
# =============================================================================
# save-history.sh - 保存 Allure 歷史趨勢資料
# 
# Allure 的「趨勢圖」需要把上一次報告的 history/ 資料夾
# 複製到 allure-results/ 中，才能顯示歷史趨勢。
# =============================================================================

ALLURE_RESULTS="/app/allure-results"
ALLURE_REPORT="/app/allure-report"
HISTORY_SOURCE="${ALLURE_REPORT}/history"
HISTORY_DEST="${ALLURE_RESULTS}/history"

if [ -d "${HISTORY_SOURCE}" ]; then
  echo "🕐 發現歷史資料，複製中..."
  cp -r "${HISTORY_SOURCE}" "${HISTORY_DEST}"
  echo "✅ 歷史資料已複製到 ${HISTORY_DEST}"
else
  echo "ℹ️  無歷史資料（首次執行或已清空），跳過..."
fi
