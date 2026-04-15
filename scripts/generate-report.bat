@echo off
REM =============================================================================
REM generate-report.bat
REM
REM 用途：接收外部 allure-results 資料夾，產生報告並啟動 Nginx 伺服器
REM
REM 使用方式：
REM   直接執行（預設讀取本資料夾內的 allure-results\）
REM     scripts\generate-report.bat
REM
REM   指定外部路徑（從別的電腦複製過來的結果）
REM     scripts\generate-report.bat "C:\Users\abc86\Desktop\allure-results"
REM =============================================================================

SET REPORT_PORT=%REPORT_PORT%
IF "%REPORT_PORT%"=="" SET REPORT_PORT=8080

SET SCRIPT_DIR=%~dp0
SET PROJECT_DIR=%SCRIPT_DIR%..
SET TARGET_RESULTS=%PROJECT_DIR%allure-results

echo ========================================
echo   Allure 報告產生器
echo ========================================

REM ─── 如果有傳入外部路徑，先複製 results ───────────────────────────────────
IF NOT "%~1"=="" (
    SET SOURCE_RESULTS=%~1
    echo.
    echo [來源] %SOURCE_RESULTS%
    echo [目標] %TARGET_RESULTS%
    echo.
    echo 正在複製 allure-results...
    IF EXIST "%TARGET_RESULTS%\" rmdir /s /q "%TARGET_RESULTS%"
    xcopy /E /I /Y "%SOURCE_RESULTS%" "%TARGET_RESULTS%"
    IF ERRORLEVEL 1 (
        echo [錯誤] 複製失敗，請確認路徑是否正確
        pause
        exit /b 1
    )
    echo 複製完成！
) ELSE (
    echo.
    echo 使用本地 allure-results\ 資料夾...
    IF NOT EXIST "%TARGET_RESULTS%\" (
        echo [錯誤] 找不到 allure-results\ 資料夾！
        echo.
        echo 請先把 allure-results 資料夾放到這裡：
        echo   %TARGET_RESULTS%
        echo.
        echo 或是指定外部路徑：
        echo   scripts\generate-report.bat "C:\你的路徑\allure-results"
        pause
        exit /b 1
    )
)

REM ─── 保存歷史趨勢資料 ────────────────────────────────────────────────────────
echo.
echo [1/3] 保存歷史趨勢資料...
IF EXIST "%PROJECT_DIR%allure-report\history\" (
    xcopy /E /I /Y "%PROJECT_DIR%allure-report\history" "%TARGET_RESULTS%\history"
    echo 歷史資料已保存（趨勢圖可顯示）
) ELSE (
    echo 首次執行，無歷史資料
)

REM ─── 產生 Allure HTML 報告 ────────────────────────────────────────────────────
echo.
echo [2/3] 產生 Allure 報告中...
cd /d "%PROJECT_DIR%"
npx allure generate allure-results --clean -o allure-report
IF ERRORLEVEL 1 (
    echo [錯誤] 報告產生失敗！請確認已安裝 allure-commandline
    echo 執行: npm ci
    pause
    exit /b 1
)
echo 報告產生完成！

REM ─── 啟動 Nginx 報告伺服器 ────────────────────────────────────────────────────
echo.
echo [3/3] 啟動 Nginx 報告伺服器...
docker-compose --profile serve up -d
IF ERRORLEVEL 1 (
    echo [錯誤] Docker 啟動失敗！請確認 Docker Desktop 已開啟
    pause
    exit /b 1
)

echo.
echo ========================================
echo   完成！
echo   請開啟瀏覽器訪問：
echo   http://localhost:%REPORT_PORT%
echo ========================================
echo.
echo 按任意鍵開啟瀏覽器...
pause > nul
start http://localhost:%REPORT_PORT%
