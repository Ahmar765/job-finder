@echo off
title Job Finder - LinkedIn connector
cd /d "%~dp0"
if exist "%~dp0JobFinderLinkedInConnector.exe" (
    "%~dp0JobFinderLinkedInConnector.exe"
    pause
    exit /b %errorlevel%
)
if exist "%~dp0dist\JobFinderLinkedInConnector\JobFinderLinkedInConnector.exe" (
    "%~dp0dist\JobFinderLinkedInConnector\JobFinderLinkedInConnector.exe"
    pause
    exit /b %errorlevel%
)
if not exist ".venv\Scripts\python.exe" (
    echo Standalone build not found. Run build_linkedin_connector.bat or setup.bat first.
    pause
    exit /b 1
)
".venv\Scripts\python.exe" -c "import flask" >nul 2>&1
if errorlevel 1 (
    echo Installing the web connector dependency...
    ".venv\Scripts\python.exe" -m pip install "Flask>=3.1.0,<4"
    if errorlevel 1 (
        pause
        exit /b 1
    )
)
".venv\Scripts\python.exe" scripts\linkedin_connector.py
pause
