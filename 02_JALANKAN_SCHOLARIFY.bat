@echo off
setlocal
set "SCHOLARIFY_PATH=%~dp0"
if not exist "%SCHOLARIFY_PATH%backend\artisan" (
 echo Backend belum lengkap. Ekstrak ZIP kembali.
 pause
 exit /b 1
)
if not exist "%SCHOLARIFY_PATH%backend\.env" (
 echo Jalankan 01_SIAPKAN_SCHOLARIFY.bat dahulu.
 pause
 exit /b 1
)
start "Scholarify Laravel API" /D "%SCHOLARIFY_PATH%backend" cmd /k php -d upload_max_filesize=8M -d post_max_size=24M -S 127.0.0.1:8000 -t public
start "Scholarify Admin PHP" /D "%SCHOLARIFY_PATH%admin_php" cmd /k php -d upload_max_filesize=8M -d post_max_size=24M -S 127.0.0.1:8081
start "Scholarify Flutter Web" /D "%SCHOLARIFY_PATH%flutter_app" cmd /k flutter run -d chrome --web-port=5173 --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
echo API: http://127.0.0.1:8000/api/health
echo Admin: http://127.0.0.1:8081/login.php
echo Flutter: http://localhost:5173
pause
