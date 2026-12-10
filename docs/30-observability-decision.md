# 30. Keputusan Observabilitas (Draf) — 11 Des 2026

Status: **draf keputusan internal**, belum disetujui pemilik/pembimbing. Bukan kebijakan privasi final.

## Konteks
- Aplikasi saat ini menyimpan log lokal sanitasi (`AppLogger`) dan tidak mengirim telemetry ke layanan eksternal.
- Gap G-11 meminta keputusan observabilitas/crash reporting.

## Opsi
| Opsi | Kelebihan | Risiko/biaya |
|---|---|---|
| A. Lokal saja (status saat ini) | Tanpa data keluar perangkat; sederhana; sesuai privasi MVP | Crash/ANR sulit dipantau pasca-rilis |
| B. Crash reporting eksternal (mis. Sentry/Firebase Crashlytics) | Deteksi crash nyata | Butuh DPA/consent update, review data yang dikirim, secret/config, dan proses retensi |
| C. Hibrida: lokal default, crash reporting opt-in | Seimbang | Butuh UI consent + konfigurasi + pengujian |

## Keputusan yang diusulkan (pending konfirmasi)
- **MVP/internal:** tetap **Opsi A (lokal saja)**.
- Tidak menambah SDK crash reporting eksternal sebelum: (1) pemilik menyetujui, (2) kebijakan privasi/consent diperbarui, (3) daftar data yang dikirim diaudit, (4) mekanisme opt-in/retensi disepakati.
- Jika nanti dipilih Opsi B/C, wajib update `docs/25-f10-privacy-consent.md`, teks kebijakan in-app, dan audit secret/data.

## Dampak
- G-11 dapat ditutup hanya setelah pemilik menyatakan keputusan final (A/B/C) dan dokumen privasi sesuai.
- Sampai ada keputusan final, status G-11: **Parsial (draf keputusan tersedia, belum disetujui)**.
