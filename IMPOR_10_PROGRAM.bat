@echo off
setlocal
cd /d "%~dp0backend"
php artisan config:clear
if errorlevel 1 goto gagal
php artisan db:seed --class=ScholarifyCatalogSeeder
if errorlevel 1 goto gagal
echo Selesai. Muat ulang aplikasi dan web admin.
pause
exit /b 0
:gagal
echo Impor belum selesai. Periksa pesan di atas.
pause
exit /b 1
