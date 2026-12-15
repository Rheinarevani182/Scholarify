@echo off
setlocal
cd /d "%~dp0backend"
php artisan config:clear
php artisan migrate:status
php artisan route:list --path=api
php artisan test
pause
