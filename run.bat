@echo off
REM ============================================================
REM  ZUFE - local run script (Windows)
REM  Double-click this file after the one-time database import
REM  described in README.md ("How to run").
REM ============================================================
setlocal
cd /d "%~dp0"

REM --- Find PHP: PATH first, then the standard XAMPP location ---
set "PHP="
where php >nul 2>nul && set "PHP=php"
if not defined PHP if exist "C:\xampp\php\php.exe" set "PHP=C:\xampp\php\php.exe"
if not defined PHP (
    echo [ZUFE] PHP was not found.
    echo Install XAMPP 8.2.x from https://www.apachefriends.org/download.html
    echo ^(it includes PHP 8.2 and MariaDB 10.4^), then run this file again.
    pause
    exit /b 1
)

echo [ZUFE] Using PHP:
"%PHP%" -v | findstr /B "PHP"

REM --- Friendly reminder: MySQL + database import are one-time steps ---
echo.
echo [ZUFE] Before the store opens, make sure:
echo   1. MySQL is started in the XAMPP Control Panel.
echo   2. The database "adminpanel" exists and database\schema.sql
echo      has been imported into it ^(README, "How to run", step 3^).
echo.
echo [ZUFE] Starting ZUFE at http://localhost:8080
echo [ZUFE] Admin panel: http://localhost:8080/adminpanel3/
echo [ZUFE] Press Ctrl+C in this window to stop the store.
echo.

start "" http://localhost:8080
"%PHP%" -S localhost:8080 -t "%~dp0"

endlocal
