# measure_cold_start.ps1 - pengukuran cold start NFR-02 (TC-17).
#
# Menjalankan aplikasi dari keadaan berhenti (force-stop) N kali, mengambil
# TotalTime dari `am start -W`, lalu melaporkan min/median/maks.
#
# CATATAN KEJUJURAN BUKTI:
# - Hasil di emulator hanya bukti sementara, bukan NFR-02 perangkat fisik.
# - Catat perangkat/AVD, versi Android, artefak (path + ukuran + hash), tanggal.
#
# Contoh:
#   powershell -File scripts/measure_cold_start.ps1 -Serial emulator-5554 `
#     -Package com.simeuluejejak.simeulue_jejak -Runs 10 `
#     -OutFile docs/evidence/nfr02_coldstart_raw.txt

param(
  [string]$Serial = 'emulator-5554',
  [string]$Package = 'com.simeuluejejak.simeulue_jejak',
  [int]$Runs = 10,
  [int]$SettleMs = 3000,
  [string]$OutFile = ''
)

$ErrorActionPreference = 'Continue'
$activity = "$Package/.MainActivity"
$times = New-Object System.Collections.Generic.List[int]
$lines = New-Object System.Collections.Generic.List[string]

function Log([string]$text) {
  Write-Host $text
  $lines.Add($text)
}

$model = (& adb -s $Serial shell getprop ro.product.model 2>$null | Out-String).Trim()
$sdk = (& adb -s $Serial shell getprop ro.build.version.sdk 2>$null | Out-String).Trim()
$release = (& adb -s $Serial shell getprop ro.build.version.release 2>$null | Out-String).Trim()

Log "# Cold start NFR-02 (TC-17)"
Log "Tanggal      : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss K')"
Log "Serial       : $Serial"
Log "Perangkat    : $model (Android $release, API $sdk)"
Log "Paket        : $Package"
Log "Activity     : $activity"
Log "Jumlah run   : $Runs"
Log ""

for ($i = 1; $i -le $Runs; $i++) {
  & adb -s $Serial shell am force-stop $Package 2>$null | Out-Null
  Start-Sleep -Milliseconds $SettleMs
  $out = (& adb -s $Serial shell am start -W -n $activity 2>&1 | Out-String)
  $m = [regex]::Match($out, 'TotalTime:\s*(\d+)')
  if ($m.Success) {
    $t = [int]$m.Groups[1].Value
    $times.Add($t)
    Log ("run {0,2}: {1} ms" -f $i, $t)
  } else {
    Log ("run {0,2}: GAGAL (TotalTime tidak ditemukan)" -f $i)
    Log ($out.Trim())
  }
}

if ($times.Count -gt 0) {
  $sorted = @($times | Sort-Object)
  $median = if ($sorted.Count % 2 -eq 1) {
    $sorted[[int][math]::Floor($sorted.Count / 2)]
  } else {
    [int](($sorted[$sorted.Count / 2 - 1] + $sorted[$sorted.Count / 2]) / 2)
  }
  Log ""
  Log ("ringkasan: n={0} min={1} median={2} max={3} rata-rata={4:N1} ms" -f `
    $times.Count, ($times | Measure-Object -Minimum).Minimum, $median, `
    ($times | Measure-Object -Maximum).Maximum, ($times | Measure-Object -Average).Average)
  Log ("target NFR-02: < 3000 ms (cold start) - PUTUSKAN BERDASARKAN PERANGKAT FISIK")
} else {
  Log ""
  Log 'Tidak ada data. Pastikan perangkat terhubung (`adb devices`) dan paket terpasang.'
}

if ($OutFile -ne '') {
  $dir = Split-Path -Parent $OutFile
  if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  $lines -join "`r`n" | Set-Content -Path $OutFile -Encoding UTF8
  Write-Host "tersimpan: $OutFile"
}
