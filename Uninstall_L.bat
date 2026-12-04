@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

rem ===================== AUTO-ELEVATE (HIDDEN) =====================
net session >nul 2>&1
if %errorLevel% neq 0 (
    powershell -NoProfile -WindowStyle Hidden -Command "Start-Process -FilePath '%~f0' -Verb RunAs -WindowStyle Hidden"
    exit /b
)
rem =================================================================

set "INSTALL_DIR=C:\ProgramData\Windows"
set "TARGET=%INSTALL_DIR%\UpdateL.bat"
set "TASKPATH=\Microsoft\Windows\UpdateL_AutoRun"

echo.
echo ====================================================
echo  GO CAI DAT UpdateL_AutoRun
echo ====================================================
echo  Install dir : %INSTALL_DIR%
echo  Target file : %TARGET%
echo  Task name   : %TASKPATH%
echo ====================================================
echo.

rem ===================== 1. DUNG TASK DANG CHAY (NEU CO) =====================
echo [1/5] Dang dung task neu dang chay...
schtasks /End /TN "%TASKPATH%" >nul 2>&1

rem ===================== 2. XOA SCHEDULED TASK =====================
echo [2/5] Dang xoa Scheduled Task...
schtasks /Delete /TN "%TASKPATH%" /F >nul 2>&1
if %errorLevel% equ 0 (
    echo        - Da xoa task: %TASKPATH%
) else (
    echo        - Task khong ton tai hoac da bi xoa truoc do
)

rem Xac nhan task da bi xoa
schtasks /Query /TN "%TASKPATH%" >nul 2>&1
if %errorLevel% equ 0 (
    echo        [WARNING] Task van con ton tai! Thu xoa lai...
    timeout /t 2 /nobreak >nul
    schtasks /Delete /TN "%TASKPATH%" /F >nul 2>&1
)

rem ===================== 3. KILL CAC TIEN TRINH LIEN QUAN =====================
echo [3/5] Dang dung cac tien trinh UpdateL.bat (neu co)...
powershell -NoProfile -WindowStyle Hidden -Command ^
  "Get-CimInstance Win32_Process -Filter ""Name='cmd.exe' OR Name='powershell.exe'"" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like '*UpdateL.bat*' -or $_.CommandLine -like '*Windows*' } | ForEach-Object { try { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue; Write-Host ('  - Da dung PID ' + $_.ProcessId) } catch {} }"

rem ===================== 4. XOA FILE UpdateL.bat + THU MUC =====================
echo [4/5] Dang xoa file va thu muc cai dat...

rem Bo attribute truoc khi xoa
if exist "%TARGET%" (
    attrib -h -s -r "%TARGET%" >nul 2>&1
    del /F /Q "%TARGET%" >nul 2>&1
)
if exist "%TARGET%" (
    echo        [WARNING] Khong the xoa: %TARGET%
    echo                  File co the dang bi lock. Thu lai sau khi reboot.
) else (
    echo        - Da xoa: %TARGET%
)

rem Xoa thu muc (chi xoa neu rong)
if exist "%INSTALL_DIR%" (
    attrib -h -s -r "%INSTALL_DIR%" >nul 2>&1
    rmdir "%INSTALL_DIR%" >nul 2>&1
)
if exist "%INSTALL_DIR%" (
    echo        [WARNING] Thu muc van con: %INSTALL_DIR%
    echo                  Co the con file khac. Kiem tra thu cong.
) else (
    echo        - Da xoa thu muc: %INSTALL_DIR%
)

rem ===================== 5. DON DEP TASK CACHE (TUY CHON) =====================
echo [5/5] Dang don dep task cache...
rem Xoa file task XML cache trong Windows\System32\Tasks (neu con)
if exist "%SystemRoot%\System32\Tasks\Microsoft\Windows\UpdateL_AutoRun" (
    del /F /Q "%SystemRoot%\System32\Tasks\Microsoft\Windows\UpdateL_AutoRun" >nul 2>&1
    echo        - Da xoa task cache file
) else (
    echo        - Khong co task cache can xoa
)

rem ===================== KIEM TRA KET QUA =====================
echo.
echo ====================================================
echo  KIEM TRA KET QUA
echo ====================================================

set "OK=1"

schtasks /Query /TN "%TASKPATH%" >nul 2>&1
if %errorLevel% equ 0 (
    echo  [X] Task van con: %TASKPATH%
    set "OK=0"
) else (
    echo  [OK] Task da bi xoa
)

if exist "%TARGET%" (
    echo  [X] File van con: %TARGET%
    set "OK=0"
) else (
    echo  [OK] File da bi xoa
)

if exist "%INSTALL_DIR%" (
    echo  [X] Thu muc van con: %INSTALL_DIR%
    set "OK=0"
) else (
    echo  [OK] Thu muc da bi xoa
)

echo.

if "!OK!"=="1" (
    echo ====================================================
    echo   GO CAI DAT THANH CONG
    echo ====================================================
    echo   - Task da bi xoa
    echo   - File da bi xoa
    echo   - Thu muc da bi xoa
    echo.
    echo   Tu lan reboot tiep theo, UpdateL.bat se KHONG con chay.
    echo ====================================================
) else (
    echo ====================================================
    echo   GO CAI DAT CHUA HOAN TAT
    echo ====================================================
    echo   Mot so muc chua the xoa (co the do file dang bi lock).
    echo   Khuyen nghi: reboot may roi chay lai file nay.
    echo ====================================================
)

echo.
timeout /t 5 /nobreak >nul

rem ===================== TU XOA INSTALLER =====================
(goto) 2>nul & del "%~f0"

exit /b 0