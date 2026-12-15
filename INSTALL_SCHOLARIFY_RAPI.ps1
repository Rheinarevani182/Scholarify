$ErrorActionPreference='Stop'
$ProjectPath=Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectPath
if (-not (Get-Command php -ErrorAction SilentlyContinue)) {throw 'PHP tidak ada di PATH. Jalankan melalui terminal Laragon.'}
& php (Join-Path $ProjectPath 'backend\tools\SETUP_DB2.php')
if ($LASTEXITCODE -ne 0) {throw 'Setup database belum selesai. Periksa pesan di atas.'}
if (-not (Test-Path -LiteralPath (Join-Path $ProjectPath 'admin_php\config.php'))) {
 Copy-Item -LiteralPath (Join-Path $ProjectPath 'admin_php\config.php.example') -Destination (Join-Path $ProjectPath 'admin_php\config.php')
}
Write-Host 'Scholarify siap. Lanjutkan 03_SIAPKAN_FLUTTER.bat dan 02_JALANKAN_SCHOLARIFY.bat.' -ForegroundColor Green
