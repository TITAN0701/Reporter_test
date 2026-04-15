@echo off
REM =============================================================================
REM run-tests.bat - Windows 本機一鍵執行腳本
REM =============================================================================

SET ENVIRONMENT=%ENVIRONMENT%
IF "%ENVIRONMENT%"=="" SET ENVIRONMENT=local

SET REPORT_PORT=%REPORT_PORT%
IF "%REPORT_PORT%"=="" SET REPORT_PORT=8080

echo ========================================
echo   Cypress + Allure 測試流程啟動
echo   環境: %ENVIRONMENT%
echo ========================================

REM 步驟 1: 清理上次結果
echo.
echo [1/4] 清理上次測試資料...
IF EXIST allure-results\ rmdir /s /q allure-results
mkdir allure-results

REM 步驟 2: 執行 Cypress 測試
echo.
echo [2/4] 執行 Cypress 測試...
npx cypress run --env ENVIRONMENT=%ENVIRONMENT%

REM 步驟 3: 複製歷史資料
echo.
echo [3/4] 保存歷史趨勢資料...
IF EXIST allure-report\history\ (
  xcopy /E /I /Y allure-report\history allure-results\history
  echo 歷史資料已複製
) ELSE (
  echo 無歷史資料（首次執行）
)

REM 步驟 4: 產生 Allure 報告
echo.
echo [4/4] 產生 Allure 報告...
npx allure generate allure-results --clean -o allure-report

echo.
echo ========================================
echo   測試完成！
echo   報告位置: allure-report\index.html
echo   啟動報告伺服器: docker-compose --profile serve up -d
echo   然後開啟 http://localhost:%REPORT_PORT%
echo ========================================
pause
