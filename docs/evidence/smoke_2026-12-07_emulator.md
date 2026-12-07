# Smoke Runtime Emulator — 7 Des 2026

Status: **validasi internal**, bukan bukti perangkat fisik, bukan bukti produksi.

## Lingkungan
- Tanggal: 2026-12-07 12:58 (+07:00)
- Host: Windows (local)
- Emulator: `Pixel_7` / `emulator-5554` (Android, booted)
- Paket: `com.simeuluejejak.simeulue_jejak`
- Artefak: `build/app/outputs/flutter-apk/app-debug.apk` (230,812,236 byte, 2026-11-29) — build debug, default `FORCE_DEMO=true`

## Langkah
1. Launch emulator Pixel_7, tunggu boot (`sys.boot_completed=1`).
2. Uninstall paket lama (jika ada) lalu install debug APK.
3. `adb logcat -c`, force-stop, lalu `am start -W -n com.simeuluejejak.simeulue_jejak/.MainActivity`.
4. UIAutomator dump: verifikasi dialog consent, lalu tap `Setuju`.
5. Navigasi tab `Rencana`, `Peta`, `Profil`, `Jelajah`.
6. Periksa logcat untuk `FATAL EXCEPTION` / `E/flutter`.

## Hasil teramati
- Cold start (`am start -W`): `TotalTime=3133 ms` (1 kali, emulator; bukan bukti NFR-02 perangkat fisik).
- Dialog consent muncul (`Setuju` terdeteksi). Setelah `Setuju`, 4 tab terdeteksi (`Jelajah`, `Rencana`, `Peta`, `Profil`).
- Navigasi 4 tab: activity tetap top untuk semua tab.
- Logcat: `FATAL=0`, `E/flutter=0` (300-500 baris terakhir setelah launch).
- Konten teramati: banner/status `MODE DEMO — bukan data nyata` dan item demo terlihat (sesuai build debug default demo).

## Keterbatasan
- Emulator saja; belum ada perangkat fisik menengah (G-05/PR-2).
- Build debug demo; bukan artefak signed/produksi dan bukan data nyata (G-02/G-03/G-06).
- Tidak ada pengukuran NFR-02 10x pada perangkat fisik.
- Hasil ini menunjukkan APK **dapat dipasang dan berjalan untuk smoke demo di emulator**, bukan klaim production-ready.
