@echo off
title He Thong Bai Xe Thong Minh 8051 - Bridge Server
cd /d "%~dp0"

echo =======================================================================
echo   [+] KHOI DONG HE THONG BAI XE THONG MINH - AI OCR VA SIMULIDE 8051
echo =======================================================================
echo.

:: 1. Kiem tra Python
python --version >nul 2>&1
if %errorlevel% neq 0 goto :CHECK_PY
set PYTHON_CMD=python
goto :PYTHON_OK

:CHECK_PY
py --version >nul 2>&1
if %errorlevel% neq 0 goto :NO_PYTHON
set PYTHON_CMD=py
goto :PYTHON_OK

:NO_PYTHON
echo [LOI] Khong tim thay Python tren may tinh cua ban!
echo.
echo Vui long cai dat Python tu: https://www.python.org/downloads/
echo (Luu y: Tich chon "Add python.exe to PATH" khi cai dat)
echo.
pause
exit /b 1

:PYTHON_OK
set PORT=8000
set URL=http://localhost:8000/mo_phong_bai_xe.html

:: 2. Tim va mo SimulIDE
set SIMULIDE_EXE=
if exist "%~dp0..\CNPMN\SimulIDE_1.1.0-SR2_Win64\SimulIDE_1.1.0-SR2_Win64\simulide.exe" set "SIMULIDE_EXE=%~dp0..\CNPMN\SimulIDE_1.1.0-SR2_Win64\SimulIDE_1.1.0-SR2_Win64\simulide.exe"
if exist "%~dp0..\SimulIDE_1.1.0-SR2_Win64\SimulIDE_1.1.0-SR2_Win64\simulide.exe" set "SIMULIDE_EXE=%~dp0..\SimulIDE_1.1.0-SR2_Win64\SimulIDE_1.1.0-SR2_Win64\simulide.exe"
if exist "C:\Users\ASUS\Downloads\CNPMN\SimulIDE_1.1.0-SR2_Win64\SimulIDE_1.1.0-SR2_Win64\simulide.exe" set "SIMULIDE_EXE=C:\Users\ASUS\Downloads\CNPMN\SimulIDE_1.1.0-SR2_Win64\SimulIDE_1.1.0-SR2_Win64\simulide.exe"

if not "%SIMULIDE_EXE%"=="" (
    echo [*] Dang mo mach mo phong SimulIDE: smart_parking.sim1...
    start "" "%SIMULIDE_EXE%" "%~dp0smart_parking.sim1"
)

:: 3. Mo trinh duyet (Chrome / Edge / Mac dinh)
set BROWSER_EXE=
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "BROWSER_EXE=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "BROWSER_EXE=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe" set "BROWSER_EXE=%LocalAppData%\Google\Chrome\Application\chrome.exe"
if "%BROWSER_EXE%"=="" if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "BROWSER_EXE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if "%BROWSER_EXE%"=="" if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" set "BROWSER_EXE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"

echo [*] Dang mo giao dien dieu khien bai xe tren trinh duyet...
if not "%BROWSER_EXE%"=="" (
    start "" "%BROWSER_EXE%" "%URL%"
) else (
    start "" "%URL%"
)

echo.
echo =======================================================================
echo  Dia chi Web: %URL%
echo  May chu Bridge Server dang hoat dong tai cong %PORT%.
echo  Giu cua so nay mo trong suot qua trinh mo phong.
echo  Nhan to hop phim Ctrl+C de dung he thong.
echo =======================================================================
echo.

:: 4. Chay Bridge Server
%PYTHON_CMD% bridge_server.py %PORT%

if %errorlevel% neq 0 (
    echo.
    echo [!] May chu da dung hoac gap loi.
    pause
)
