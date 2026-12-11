# Bukti NFR-02 — Cold start 10x (emulator, build profile) — 12 Des 2026

Status: **validasi internal di emulator**, bukan bukti perangkat fisik menengah (G-05), bukan klaim production ready.

## Lingkungan
| Item | Nilai |
|---|---|
| Tanggal | 2026-12-12 00:00 (+07:00) |
| Perangkat | `emulator-5554`, AVD `Pixel_7`, `sdk_gphone16k_x86_64`, Android 17 (API 37) |
| Artefak | `build/app/outputs/flutter-apk/app-profile.apk` |
| Ukuran | 94.491.357 byte |
| SHA-256 | `A334527101383A28F6D501DDDB4D4E9C358DB87F72846F5FDB0FCECAFE301163` |
| Mode | `flutter build apk --profile --dart-define=FORCE_DEMO=true` (AOT, data demo) |
| Metode | `scripts/measure_cold_start.ps1 -Runs 10 -SettleMs 2000`, `am force-stop` + `am start -W` |

## Hasil (10 run)
| Run | TotalTime (ms) |
|---|---|
| 1 | 1038 |
| 2 | 1159 |
| 3 | 1046 |
| 4 | 1243 |
| 5 | 1084 |
| 6 | 1033 |
| 7 | 953 |
| 8 | 1043 |
| 9 | 962 |
| 10 | 964 |

- min 953 ms, **median 1040 ms**, max 1243 ms, rata-rata 1052,5 ms.
- **10/10 run < 3000 ms** pada emulator.
- Raw output: [`nfr02_profile_coldstart_emulator_2026-12-12.txt`](nfr02_profile_coldstart_emulator_2026-12-12.txt)

## Smoke singkat artefak yang sama
- Install bersih (`uninstall` lalu `install`) berhasil; `versionName=0.1.0`.
- Launch: `Status: ok`, `TotalTime: 1257 ms`.
- Dialog consent muncul; setelah `Setuju`, 4 tab terdeteksi (`Jelajah`, `Rencana`, `Peta`, `Profil`).
- Logcat 800 baris terakhir: `FATAL EXCEPTION = 0`, `E/flutter = 0`.

## Keterbatasan (penting)
1. Emulator, bukan perangkat fisik menengah → G-05 dan PR-2 tetap terbuka.
2. Build **profile demo**, bukan build release signed dengan data nyata → angka ini tidak boleh diklaim sebagai NFR-02 final.
3. Pengukuran sebelumnya (9–12 s) terjadi saat CPU host dipakai bersamaan (dua emulator + Docker) dan **tidak dipakai** sebagai bukti.
4. Host load saat pengukuran ~8% (setelah warm-up), tetapi bukan kontrol lingkungan yang ketat.

## Kesimpulan
Cold start build profile demo di emulator memenuhi ambang `< 3 s` pada 10/10 run (median 1040 ms). Ini memperkuat indikasi tidak ada regresi startup besar, tetapi **belum** menutup PR-3/G-07 karena perangkat fisik dan build rilis data nyata belum diuji.
