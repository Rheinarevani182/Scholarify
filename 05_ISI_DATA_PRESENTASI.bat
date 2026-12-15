@echo off
setlocal
cd /d "%~dp0"
php backend\tools\SETUP_DB2.php
pause
