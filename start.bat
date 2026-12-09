@echo off
REM Double-click this file on Windows (or run .\start.bat in PowerShell)
REM to set up (first time) and start the website.
setlocal
cd /d "%~dp0backend"
set PYTHONUTF8=1

REM A venv copied from macOS/Linux has bin\ instead of Scripts\ and will not work.
if exist venv if not exist venv\Scripts\python.exe (
  echo Existing venv was not created on Windows - recreating it...
  rmdir /s /q venv
)
if exist venv\Scripts\python.exe goto have_venv

REM Find a real Python. "where python" is not enough: Windows ships a
REM Microsoft Store placeholder python.exe that only opens the Store.
set "PY="
py -3 --version >nul 2>nul && set "PY=py -3"
if not defined PY (
  python -c "import sys" >nul 2>nul && set "PY=python"
)
if not defined PY (
  for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python3*") do (
    if exist "%%D\python.exe" set "PY="%%D\python.exe""
  )
)
if not defined PY (
  echo Python is not installed.
  echo Install Python 3.10+ from https://www.python.org/downloads/
  echo   or run:  winget install Python.Python.3.12
  echo IMPORTANT: tick "Add python.exe to PATH" during installation.
  pause
  exit /b 1
)

echo Creating virtual environment...
%PY% -m venv venv
if errorlevel 1 (
  echo Could not create the virtual environment.
  pause
  exit /b 1
)

:have_venv
venv\Scripts\python.exe -m pip install -q --disable-pip-version-check -r requirements.txt
if errorlevel 1 (
  echo Installing requirements failed. Check your internet connection.
  pause
  exit /b 1
)

if not exist .env (
  copy .env.example .env >nul
  echo Created backend\.env - edit it to turn on email.
)

start "" /b cmd /c "timeout /t 3 >nul & start http://localhost:5000"
venv\Scripts\python.exe app.py
pause
