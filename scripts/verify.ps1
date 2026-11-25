$ErrorActionPreference = 'Stop'

$flutter = 'C:\fikri\flutter\bin\flutter.bat'
if (-not (Test-Path $flutter)) { throw 'Flutter SDK tidak ditemukan di C:\fikri\flutter' }

& $flutter pub get
& $flutter analyze
& $flutter test

Write-Host 'Verifikasi dasar lulus.' -ForegroundColor Green