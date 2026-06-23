@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ============================================================
echo   愛愛院管理系統 啟動中…
echo   （含網站 + Excel 設計權杖自動套用 + 區網開放）
echo.
echo   啟動成功後，請保持這個黑色視窗開著。
echo   要關閉系統，直接關掉這個視窗即可。
echo ============================================================
echo.
"C:\Users\Acer\scoop\apps\nodejs-lts\current\npm.cmd" run dev
echo.
echo 系統已停止。按任意鍵關閉視窗。
pause >nul
