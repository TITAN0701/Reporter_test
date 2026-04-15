@echo off
chcp 65001 > nul
SETLOCAL EnableDelayedExpansion

REM =============================================================================
REM pipeline.bat - 一鍵測試報告流程（含互動 Spec 選單）
REM =============================================================================

SET PROJECT_DIR=%~dp0..
SET CONFIG_FILE=%PROJECT_DIR%pipeline.config

REM ─── 讀取 pipeline.config ────────────────────────────────────────────────────
IF NOT EXIST "%CONFIG_FILE%" (
    echo [錯誤] 找不到設定檔：%CONFIG_FILE%
    pause & exit /b 1
)

FOR /F "usebackq tokens=1,* delims==" %%A IN ("%CONFIG_FILE%") DO (
    SET "KEY=%%A"
    SET "VAL=%%B"
    REM 去除前後空白
    SET "KEY=!KEY: =!"
    REM 跳過註解行
    IF NOT "!KEY:~0,1!"=="#" IF NOT "!KEY!"=="" (
        SET "!KEY!=!VAL!"
    )
)

IF "%REPORT_PORT%"==""       SET REPORT_PORT=8080
IF "%AUTO_OPEN_BROWSER%"=="" SET AUTO_OPEN_BROWSER=true

SET TARGET_RESULTS=%PROJECT_DIR%allure-results
SET TARGET_REPORT=%PROJECT_DIR%allure-report

REM ─── 顯示標題 ───────────────────────────────────────────────────────────────
cls
echo.
echo  ╔══════════════════════════════════════════════╗
echo  ║      Cypress + Allure 一鍵測試報告流程       ║
echo  ╠══════════════════════════════════════════════╣
echo  ║  來源專案：%SOURCE_PROJECT%
echo  ║  報告網址：http://localhost:%REPORT_PORT%
echo  ╚══════════════════════════════════════════════╝
echo.

REM ─── 從 config 動態讀出所有 SPEC_ 群組 ──────────────────────────────────────
SET SPEC_COUNT=0
SET MENU_NUM=0

FOR /F "usebackq tokens=1,* delims==" %%A IN ("%CONFIG_FILE%") DO (
    SET "KEY=%%A"
    SET "VAL=%%B"
    SET "KEY=!KEY: =!"
    IF NOT "!KEY:~0,1!"=="#" IF NOT "!KEY!"=="" (
        REM 只處理 SPEC_ 開頭的 key
        IF "!KEY:~0,5!"=="SPEC_" (
            SET /A SPEC_COUNT+=1
            SET "SPEC_NAME_!SPEC_COUNT!=!KEY:~5!"
            SET "SPEC_PATH_!SPEC_COUNT!=!VAL!"
        )
    )
)

REM ─── 顯示選單 ────────────────────────────────────────────────────────────────
echo  請選擇要執行的測試範圍：
echo  ──────────────────────────────────────────────
FOR /L %%i IN (1,1,%SPEC_COUNT%) DO (
    echo   [%%i] !SPEC_NAME_%%i!   ^(!SPEC_PATH_%%i!^)
)
echo   [C] 自訂 Spec 路徑（手動輸入）
echo   [Q] 離開
echo  ──────────────────────────────────────────────
echo.
SET /P USER_CHOICE= 請輸入數字或選項：

REM ─── 處理使用者選擇 ──────────────────────────────────────────────────────────
IF /I "%USER_CHOICE%"=="Q" (
    echo 已取消，再見！
    exit /b 0
)

IF /I "%USER_CHOICE%"=="C" (
    echo.
    SET /P CUSTOM_SPEC= 請輸入 Spec 路徑（相對於來源專案，例如 cypress/e2e/auth/*.cy.js）：
    SET SELECTED_SPEC=!CUSTOM_SPEC!
    SET SELECTED_NAME=自訂
    GOTO :RUN_PIPELINE
)

REM 數字選項
SET /A CHOSEN=%USER_CHOICE% 2>nul
IF %CHOSEN% GEQ 1 IF %CHOSEN% LEQ %SPEC_COUNT% (
    SET "SELECTED_SPEC=!SPEC_PATH_%CHOSEN%!"
    SET "SELECTED_NAME=!SPEC_NAME_%CHOSEN%!"
    GOTO :RUN_PIPELINE
)

echo [錯誤] 無效的選項：%USER_CHOICE%
pause & exit /b 1

REM ─── 執行主流程 ──────────────────────────────────────────────────────────────
:RUN_PIPELINE
echo.
echo  ══════════════════════════════════════════════
echo   執行範圍：%SELECTED_NAME%
echo   Spec    ：%SELECTED_SPEC%
echo  ══════════════════════════════════════════════

REM 確認來源專案存在
IF NOT EXIST "%SOURCE_PROJECT%\" (
    echo [錯誤] 找不到來源專案！請修改 pipeline.config 的 SOURCE_PROJECT
    pause & exit /b 1
)

REM ── Step 1：執行 Cypress 測試 ─────────────────────────────────────────────
echo.
echo [Step 1/4] 執行 Cypress 測試...
cd /d "%SOURCE_PROJECT%"

IF EXIST "allure-results\" rmdir /s /q "allure-results"

npx cypress run --spec "%SELECTED_SPEC%"
REM 測試失敗不中斷（繼續產報告）

REM ── Step 2：複製 allure-results ───────────────────────────────────────────
echo.
echo [Step 2/4] 複製測試結果...
cd /d "%PROJECT_DIR%"

IF NOT EXIST "%SOURCE_PROJECT%\allure-results\" (
    echo [錯誤] 找不到 allure-results，請確認 cypress.config.js 的 allureCypress 設定
    pause & exit /b 1
)

IF EXIST "%TARGET_RESULTS%\" rmdir /s /q "%TARGET_RESULTS%"
xcopy /E /I /Y "%SOURCE_PROJECT%\allure-results" "%TARGET_RESULTS%" > nul
echo   複製完成！

REM ── Step 3：保存 history + 產生報告 ───────────────────────────────────────
echo.
echo [Step 3/4] 產生 Allure 報告...

IF EXIST "%TARGET_REPORT%\history\" (
    xcopy /E /I /Y "%TARGET_REPORT%\history" "%TARGET_RESULTS%\history" > nul
    echo   歷史趨勢資料已保存
)

npx allure generate "%TARGET_RESULTS%" --clean -o "%TARGET_REPORT%"
IF ERRORLEVEL 1 (
    echo [錯誤] 報告產生失敗，請先執行 npm ci
    pause & exit /b 1
)
echo   報告產生完成！

REM ── Step 4：重啟 Nginx ──────────────────────────────────────────────────
echo.
echo [Step 4/4] 更新報告伺服器...
docker-compose --profile serve down > nul 2>&1
docker-compose --profile serve up -d
IF ERRORLEVEL 1 (
    echo [錯誤] Docker 啟動失敗，請確認 Docker Desktop 已開啟
    pause & exit /b 1
)

REM ── 完成 ────────────────────────────────────────────────────────────────
echo.
echo  ╔══════════════════════════════════════════════╗
echo  ║  完成！報告網址：http://localhost:%REPORT_PORT%   ║
echo  ╚══════════════════════════════════════════════╝
echo.

IF "%AUTO_OPEN_BROWSER%"=="true" (
    timeout /t 2 > nul
    start http://localhost:%REPORT_PORT%
) ELSE (
    pause
)
