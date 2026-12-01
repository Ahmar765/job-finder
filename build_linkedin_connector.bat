@echo off
setlocal
cd /d "%~dp0"

set "PYTHON=.venv\Scripts\python.exe"
if not exist "%PYTHON%" (
    echo Python virtual environment not found. Run setup.bat first.
    pause
    exit /b 1
)

echo Installing connector build dependencies...
"%PYTHON%" -m pip install -r requirements-connector-build.txt
if errorlevel 1 (
    echo Dependency installation failed.
    pause
    exit /b 1
)

echo Packaging the standalone Windows connector...
"%PYTHON%" -m PyInstaller --noconfirm --clean --onedir --console ^
    --name JobFinderLinkedInConnector ^
    --paths scripts ^
    --add-data "config\settings.yaml;config" ^
    scripts\linkedin_connector.py
if errorlevel 1 (
    echo Packaging failed.
    pause
    exit /b 1
)

copy /y start_linkedin_connector.bat dist\JobFinderLinkedInConnector\StartConnector.bat >nul
if not exist web\downloads mkdir web\downloads
powershell -NoProfile -Command "Compress-Archive -Path 'dist\JobFinderLinkedInConnector' -DestinationPath 'web\downloads\JobFinderLinkedInConnector-win-x64.zip' -Force"
if errorlevel 1 (
    echo ZIP creation failed.
    pause
    exit /b 1
)
echo.
echo Build ready in dist\JobFinderLinkedInConnector
echo Website download ready in web\downloads\JobFinderLinkedInConnector-win-x64.zip
echo Deploy Firebase Hosting to publish the download.
pause
