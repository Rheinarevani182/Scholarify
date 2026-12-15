@echo off
setlocal
cd /d "%~dp0"
where php >nul 2>nul
if errorlevel 1 (
 echo PHP belum ada di PATH. Buka Terminal Laragon, lalu jalankan file ini.
 pause
 exit /b 1
)
if not exist "backend\vendor\autoload.php" (
 echo Menyiapkan dependency Laravel...
 pushd backend
 call composer install --no-interaction --prefer-dist
 if errorlevel 1 (
  popd
  pause
  exit /b 1
 )
 popd
)
php backend\tools\SETUP_DB2.php
if errorlevel 1 (
 pause
 exit /b 1
)
if not exist "admin_php\config.php" copy "admin_php\config.php.example" "admin_php\config.php" >nul
echo.
echo Selesai. Lanjutkan 03_SIAPKAN_FLUTTER.bat lalu 02_JALANKAN_SCHOLARIFY.bat.
pause
