$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$flutter = 'C:\fikri\flutter\bin\flutter.bat'
$dart = 'C:\fikri\flutter\bin\cache\dart-sdk\bin\dart.exe'

if (-not (Test-Path $flutter)) { throw "Flutter tidak ditemukan: $flutter" }
if (-not (Test-Path $dart)) { throw "Dart tidak ditemukan: $dart" }

function Invoke-Check {
    param(
        [Parameter(Mandatory = $true)][string]$Label,
        [Parameter(Mandatory = $true)][string[]]$Command
    )
    Write-Host "== $Label ==" -ForegroundColor Cyan
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & $Command[0] $Command[1..($Command.Count - 1)] 2>&1 |
            ForEach-Object {
                if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.ToString() } else { $_ }
            }
        $code = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previous
    }
    if ($code -ne 0) { throw "$Label gagal dengan exit code $code" }
    Write-Host "$Label lulus (exit 0)" -ForegroundColor Green
}

Invoke-Check -Label 'Prasyarat Dart' -Command @($dart, '--version')
Invoke-Check -Label 'Prasyarat Flutter' -Command @($flutter, '--version')
Invoke-Check -Label '1/4 dart format' -Command @($dart, 'format', '--output=none', '--set-exit-if-changed', 'lib', 'test')
Invoke-Check -Label '2/4 flutter analyze' -Command @($flutter, 'analyze')
Invoke-Check -Label '3/4 flutter test' -Command @($flutter, 'test', '--reporter', 'compact')
Invoke-Check -Label '4/4 git diff --check' -Command @('git', 'diff', '--check')
Invoke-Check -Label 'Build debug' -Command @($flutter, 'build', 'apk', '--debug')

Write-Host @'
Verifikasi statik dan build debug selesai.
Langkah runtime berikutnya (manual, urutan baseline F-09):
  adb shell am force-stop com.simeuluejejak.simeulue_jejak
  adb install -r build\app\outputs\flutter-apk\app-debug.apk
  adb shell am start -n com.simeuluejejak.simeulue_jejak/.MainActivity
  # pilih tab Peta, lalu:
  adb shell input keyevent HOME
  adb shell am kill com.simeuluejejak.simeulue_jejak
  adb shell am start -n com.simeuluejejak.simeulue_jejak/.MainActivity
  adb shell uiautomator dump /sdcard/window.xml
  adb shell cat /sdcard/window.xml
  adb logcat -d | Select-String "E/flutter|FATAL EXCEPTION"
'@ -ForegroundColor Yellow
