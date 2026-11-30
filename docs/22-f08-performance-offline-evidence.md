# 22. Bukti F-08 — Cold start dan render peta offline

Status dokumen: validasi internal, 26–27 Nov 2026. Bukan persetujuan pembimbing dan bukan klaim production ready.

## 22.1 Tujuan dan ruang lingkup

Temuan F-08 ([`20-prd-srs-validation.md`](20-prd-srs-validation.md) §20.3) menuntut dua bukti:

1. NFR-02 — cold start `< 3 s` pada perangkat Android menengah (TC-17).
2. NFR-01/TC-12 — peta dan marker tetap tergambar tanpa jaringan setelah tile diunduh.

Pengujian ini dilakukan di emulator, bukan perangkat fisik menengah. Karena variabel signing release (`SIMEULUE_STORE_PASSWORD`, `SIMEULUE_KEY_PASSWORD`, `SIMEULUE_KEY_ALIAS`, `SIMEULUE_KEYSTORE_FILE`) tidak tersedia, pengukuran cold start memakai artefak rilis 25 Nov yang sudah ada, sedangkan uji render offline memakai build debug `MODE DEMO`. Keduanya dicatat terpisah.

## 22.2 Lingkungan dan artefak

| Item | Nilai |
|---|---|
| Perangkat | `emulator-5554`, AVD `Pixel_7`, Android 17 (API 37), resolusi 1080×2400 |
| Artefak cold start | `build/app/outputs/flutter-apk/app-release-p0c-env-verify.apk`, 71.725.565 byte, 25 Nov 2026; tidak dibangun ulang setelah F-07 (perubahan F-07 hanya label) |
| Artefak uji offline | `build/app/outputs/flutter-apk/app-debug.apk`, 26 Nov 2026; `MODE DEMO — bukan data nyata`, 10 destinasi sintetis |
| Perbaikan pendukung | `android/app/build.gradle.kts`: `canSignRelease` kini hanya benar jika kredensial signing benar-benar ada (file plaintext atau lengkap env), sehingga `flutter build apk --debug` tidak lagi meminta `SIMEULUE_KEY_PASSWORD` akibat penanda `env:` di `android/key.properties` |

## 22.3 Pengukuran cold start

Prosedur tiap percobaan: `am force-stop` → jeda 1200–1500 ms → `logcat -c` → `am start -W -n com.simeuluejejak.simeulue_jejak/.MainActivity` → baca `TotalTime`. Sesi B juga membaca `ActivityTaskManager: Fully drawn ... +NsNms`. `TimeToTab` pada sesi A diukur dengan polling `uiautomator dump` sampai node `Jelajah` muncul.

**Sesi A — 26 Nov 2026, GPU gfxstream:**

| Percobaan | `TotalTime` (ms) | `TimeToTab` (ms) | UI siap |
|---|---:|---:|---|
| 1 | 2436 | 8752 | ya |
| 2 | 1104 | 6793 | ya |
| 3 | 1278 | 6172 | ya |
| 4 | 1087 | 10139 | ya |
| 5 | 1129 | 6238 | ya |
| **Median** | **1129** | **6793** | — |
| **Rentang** | **1087–2436** | **6172–10139** | — |

**Sesi B — 27 Nov 2026, GPU swiftshader, jaringan dipulihkan:**

| Percobaan | `TotalTime` (ms) | `Fully drawn` (ms) |
|---|---:|---:|
| 1 | 2059 | 2059 |
| 2 | 2998 | 2998 |
| 3 | 4411 | 4411 |
| 4 | 2788 | 2788 |
| 5 | 1417 | 1417 |
| **Median** | **2788** | **2788** |
| **Rentang** | **1417–4411** | **1417–4411** |

Bukti mentah: [`evidence/f08_coldstart_raw.txt`](evidence/f08_coldstart_raw.txt).

**Interpretasi.** Dari 10 percobaan gabungan, 9 berada di bawah 3000 ms dan median gabungan 1738 ms; satu outlier 4411 ms terjadi pada sesi swiftshader. Pada sesi B, `TotalTime` sama dengan `Fully drawn`, sehingga metrik `am start -W` juga merepresentasikan gambar pertama aktivitas pada konfigurasi tersebut. `TimeToTab` (6–10 s pada sesi A) tidak dipakai sebagai bukti NFR-02 karena mencakup overhead polling berulang. Performa dipengaruhi backend GPU emulator, sehingga hasil ini tidak dapat digeneralisasi ke perangkat menengah fisik.

**Kesimpulan cold start:** target `< 3 s` **terpenuhi pada mayoritas percobaan, tetapi tidak konsisten** (1/10 melebihi 3000 ms). NFR-02 diberi status `P`, bukan `S4`. Klaim tanpa syarat "cold start `< 3 s`" tidak dibuat.

## 22.4 Render peta tanpa jaringan

Kondisi jaringan diverifikasi sebelum peluncuran ulang:

```
settings get global airplane_mode_on   -> 1
svc wifi disable; svc data disable
dumpsys connectivity                    -> Active default network: none
ping -c 1 -W 2 8.8.8.8                  -> connect: Network is unreachable
```

Aplikasi di-`force-stop`, logcat dibersihkan, layar dibangunkan, lalu diluncurkan. Setelah tab `Peta` dipilih, UI dump dan screenshot diambil.

| Pemeriksaan | Hasil |
|---|---|
| Tab aktif | `Peta\nTab 3 of 4` hadir |
| Waypoint | `Waypoint tujuan\nTitik Demo 01 - Pantai Sintetis` hadir |
| Panel cache | `Cache peta: unduh region 10 destinasi aktif (maks. 5.000 tile)` hadir — label F-07 tanpa kata “demo” pada kalimat unduhan |
| Banner data | `MODE DEMO — bukan data nyata. Nama, koordinat, dan jam buka hanya untuk pengujian.` hadir |
| Marker/posisi | `Posisi saya` dan `Posisi belum tersedia.` hadir |
| Ukuran cache | `app_flutter/fmtc/data.mdb` 262.144 byte + `lock.mdb` 8192 byte; `du -sh` → 276K, tetap setelah beberapa kali restart emulator dengan `-no-snapshot-load` |
| Logcat | `E/flutter` = 0, `FATAL EXCEPTION` = 0, `Unduhan peta gagal`/`Cache peta gagal` = 0 dari 331.869 byte logcat |
| Screenshot | `f08_offline_peta.png`, 1080×2400, 167.132 byte |

Analisis piksel pada wilayah peta `(45,260)–(1035,1255)`: 745 warna unik, warna dominan `(170,211,223)` sebanyak 895.334 piksel (warna tile air OpenStreetMap), deviasi standar RGB 34.8/35.5/34.3, kepadatan tepi 0,0042. Pola ini konsisten dengan ubin peta yang tergambar, bukan latar polos. Bukti visual tetap dibatasi oleh keterbatasan pembacaan gambar dalam sesi ini: analisis dilakukan secara programatik, bukan inspeksi manual.

File bukti: [`evidence/f08_offline_window_peta.xml`](evidence/f08_offline_window_peta.xml), [`evidence/f08_offline_peta.png`](evidence/f08_offline_peta.png), [`evidence/f08_offline_logcat_safe.txt`](evidence/f08_offline_logcat_safe.txt).

**Kesimpulan offline:** render peta, marker, dan waypoint tetap tampil tanpa jaringan setelah cache terisi. Ini membuktikan alur offline fungsional pada **build debug berdata demo sintetis**. Render offline dengan dataset nyata 8–12 destinasi dan artefak rilis tetap `S1`.

## 22.5 Status temuan dan dampak matriks

| Temuan/cakupan | Status sebelum | Status sesudah |
|---|---|---|
| F-08 cold start (`TotalTime`/`Fully drawn`) | Terbuka, `S1` | Terukur 10x; 9/10 < 3000 ms; status `P` karena ada outlier |
| F-08 UI-ready rilis | Terbuka, `S1` | `Fully drawn` sesi B terukur, tetapi sehingga perangkat fisik menengah belum diuji tetap `P` |
| F-08 render offline (TC-12) | Terbuka, `S1` | `S4` pada build debug `MODE DEMO`; produksi/nyata `S1` |
| F-08 secara keseluruhan | Terbuka | **Sebagian terverifikasi**; tidak production ready |

Perubahan matriks: TC-12 dan TC-17 di [`10-rtm.md`](10-rtm.md) dibedakan per cakupan; FR-06, NFR-01, NFR-02, dan NFR-03 mengikuti status tersebut. Pernyataan "belum dicatat" di [`01-srs.md`](01-srs.md), [`09-prd.md`](09-prd.md), dan [`15-roadmap-mapping.md`](15-roadmap-mapping.md) disesuaikan.

## 22.6 Batasan yang tetap berlaku

- Tidak ada build rilis baru setelah F-07 karena env signing tidak tersedia; artefak 25 Nov mendahului koreksi label.
- Data uji offline adalah 10 destinasi sintetis dengan koordinat seperti `0.010, 0.020`, bukan destinasi nyata Simeulue.
- Emulator rentan crash GPU pada sesi panjang; setiap sesi uji memakai `-no-snapshot-load`. Sesi A memakai backend gfxstream, sesi B swiftshader; perbedaan ini memengaruhi angka cold start. Hasil tidak dapat digeneralisasi ke perangkat fisik menengah.
- F-09 (lifecycle/process-death) memiliki analisis, baseline, patch, dan verifikasi ulang di `docs/23` §23.9: baseline tab tidak dipulihkan setelah `am kill`; pasca-patch 29 Nov tab dipulihkan (`S4`), PIN tetap terkunci (`S4`), rencana tersimpan dimuat (`S4`), dan rotasi tetap `P`. F-10 ditutup untuk ruang lingkup yang disepakati pada 29 Nov (`docs/25`), sedangkan dataset 8–12 destinasi dan review pembimbing tetap terbuka.
- Verifikasi statik/`flutter test` terakhir tercatat **88 passed, 0 failed** setelah F-10 (83 pada verifikasi F-09), `flutter analyze` No issues found!, `dart format` 0 file berubah, `git diff --check` exit 0, dan build debug berhasil pada 29 Nov (230.812.236 byte). Angka 80 (26 Nov) tetap menjadi catatan historis sebelum test F-09 ditambahkan; upaya 27–28 Nov sempat terblokir oleh Application Control/Device Guard, lalu terselesaikan pada 29 Nov. Hasil lama tidak diubah atau diklaim sebagai hasil baru.
- Tidak ada deploy, migrasi produksi, rotasi kunci, unggah Play Store, remote/push, atau commit tanpa permintaan eksplisit.
