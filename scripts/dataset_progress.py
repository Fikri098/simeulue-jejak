#!/usr/bin/env python3
"""Laporan progres dataset terverifikasi untuk gate G-06 / PR-4.

Bersifat baca-saja: tidak mengubah CSV, tidak mengarang data.

Jalankan dari root project:
    python scripts/dataset_progress.py
    python scripts/dataset_progress.py --target 12
"""
from __future__ import annotations

import argparse
import csv
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VERIFIED = os.path.join(ROOT, "data", "verified")

REQUIRED_FIELDS = [
    "id",
    "slug",
    "name",
    "category",
    "latitude",
    "longitude",
    "description",
    "access_status",
    "verified_by",
    "verified_at",
    "verification_method",
]

# Aturan docs: sumber wajib ada, boleh source_url atau source_note.
SOURCE_FIELDS = ["source_url", "source_note"]

MIN_DESTINATIONS = 8
MAX_DESTINATIONS = 12


def read_csv(path: str) -> tuple[list[str], list[dict[str, str]]]:
    if not os.path.exists(path):
        return [], []
    with open(path, newline="", encoding="utf-8-sig") as handle:
        reader = csv.DictReader(handle)
        rows = [row for row in reader if any((value or "").strip() for value in row.values())]
        return list(reader.fieldnames or []), rows


def main() -> int:
    parser = argparse.ArgumentParser(description="Progres dataset G-06 (PR-4)")
    parser.add_argument("--target", type=int, default=MIN_DESTINATIONS)
    args = parser.parse_args()

    target = max(MIN_DESTINATIONS, min(MAX_DESTINATIONS, args.target))

    dest_fields, destinations = read_csv(os.path.join(VERIFIED, "destinations.csv"))
    edge_fields, edges = read_csv(os.path.join(VERIFIED, "travel_edges.csv"))
    log_fields, log_rows = read_csv(os.path.join(VERIFIED, "verification_log.csv"))

    print("=== Progres dataset terverifikasi (G-06 / PR-4) ===")
    print(f"destinations     : {len(destinations)} (target {MIN_DESTINATIONS}-{MAX_DESTINATIONS}; target dipakai {target})")
    print(f"travel_edges     : {len(edges)} (minimal 1 per destinasi)")
    print(f"verification_log : {len(log_rows)} entri")
    print()

    if not destinations:
        print("Tidak ada baris destinasi terverifikasi. Gate G-06 belum bisa dinilai.")
        return 1

    missing_header = [name for name in REQUIRED_FIELDS if name not in dest_fields]
    if missing_header:
        print("Kolom wajib hilang di destinations.csv: " + ", ".join(missing_header))
        print("Perbaiki header sebelum menambah data.")
        return 1

    incomplete: list[tuple[str, list[str]]] = []
    for row in destinations:
        empty = [name for name in REQUIRED_FIELDS if not (row.get(name) or "").strip()]
        if not any((row.get(name) or "").strip() for name in SOURCE_FIELDS):
            empty.append("source_url/source_note")
        if empty:
            incomplete.append((row.get("slug") or row.get("id") or "<tanpa-id>", empty))

    if incomplete:
        print("Baris dengan kolom wajib kosong:")
        for slug, fields in incomplete:
            print(f"  - {slug}: {', '.join(fields)}")
    else:
        print("Semua baris destinasi memiliki kolom wajib terisi.")

    dest_ids = {(row.get("id") or "").strip() for row in destinations}
    edge_ids = {(row.get("from_id") or "").strip() for row in edges} | {
        (row.get("to_id") or "").strip() for row in edges
    }
    isolasi = sorted(dest_ids - edge_ids)
    if isolasi:
        print(f"Destinasi tanpa edge: {len(isolasi)} ({', '.join(isolasi[:5])}{'...' if len(isolasi) > 5 else ''})")
    else:
        print("Setiap destinasi memiliki minimal satu edge.")

    print()
    remaining = target - len(destinations)
    if remaining > 0:
        print(f"Status: BELUM memenuhi target {target}. Kurang {remaining} destinasi terverifikasi.")
    elif len(destinations) > MAX_DESTINATIONS:
        print(f"Status: melebihi batas {MAX_DESTINATIONS} destinasi; tinjau cakupan.")
    else:
        print(f"Status: jumlah destinasi memenuhi target {target}.")
        print("Langkah lanjut: jalankan scripts/validate_dataset.py, lalu scripts/csv_to_seed.py,")
        print("sinkronkan ke Supabase staging, dan uji katalog data nyata di perangkat.")
    print()
    print("Catatan: jumlah bukan satu-satunya syarat. Setiap baris tetap harus punya sumber,")
    print("tanggal, dan metode verifikasi yang dapat diperiksa (lihat docs/28 §G-06).")
    return 0 if remaining <= 0 and not incomplete else 2


if __name__ == "__main__":
    sys.exit(main())
