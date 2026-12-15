@echo off
setlocal
cd /d "%~dp0flutter_app"
call flutter pub get
if errorlevel 1 (
 pause
 exit /b 1
)
echo Flutter siap. Jalankan 02_JALANKAN_SCHOLARIFY.bat.
pause
