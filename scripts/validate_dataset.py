#!/usr/bin/env python3
"""Validasi dataset terverifikasi Simeulue Jejak.

Jalankan dari root project:
    python scripts/validate_dataset.py
"""
import argparse
import csv
import json
import os
import re
import sys
from datetime import datetime

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VERIFIED = os.path.join(ROOT, "data", "verified")

VALID_CATEGORIES = {"alam", "pantai", "budaya", "sejarah", "kuliner", "lainnya"}
VALID_ACCESS = {"terbuka", "bermusim", "perlu_panduan", "akses_terbatas", "ditutup"}
VALID_MODES = {"motor", "mobil", "jalan_kaki", "kapal"}
VALID_METHODS = {"gps_lapangan", "peta_publik", "wawancara", "sumber_resmi"}
VALID_EDGE_SOURCES = {"gps_lapangan", "estimasi_peta", "wawancara"}

SCOPE_LIMITS = {"pilot": (3, 12), "full": (8, 12)}

UUID_RE = re.compile(r"^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", re.I)
SLUG_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
LAT_RANGE = (2.1, 2.9)
LON_RANGE = (95.0, 96.5)

errors = []
warnings = []


def fail(msg):
    errors.append(msg)


def warn(msg):
    warnings.append(msg)


def is_iso8601(value):
    try:
        datetime.fromisoformat(value.replace("Z", "+00:00"))
        return True
    except (ValueError, AttributeError):
        return False


def read_csv(path):
    if not os.path.exists(path):
        fail(f"File tidak ditemukan: {path}")
        return None, None
    with open(path, newline="", encoding="utf-8-sig") as f:
        reader = csv.DictReader(f)
        rows = list(reader)
        return reader.fieldnames or [], rows


def check_required_columns(name, fields, required):
    missing = [c for c in required if c not in fields]
    if missing:
        fail(f"{name}: kolom wajib hilang: {', '.join(missing)}")


def validate_destinations(min_dest=3, max_dest=12):
    path = os.path.join(VERIFIED, "destinations.csv")
    fields, rows = read_csv(path)
    if rows is None:
        return [], set()

    check_required_columns("destinations.csv", fields, [
        "id", "slug", "name", "category", "latitude", "longitude",
        "description", "access_status", "verified_by", "verified_at",
        "verification_method",
    ])

    if not rows:
        fail("destinations.csv: kosong")
        return [], set()

    if len(rows) < min_dest:
        fail(f"destinations.csv: hanya {len(rows)} destinasi (minimal {min_dest} untuk scope aktif)")
    if len(rows) > max_dest:
        fail(f"destinations.csv: {len(rows)} destinasi (maksimal {max_dest})")

    ids = set()
    names = set()
    for i, row in enumerate(rows, start=2):
        prefix = f"destinations.csv baris {i}"

        # id UUID
        if not UUID_RE.match(row.get("id", "").strip()):
            fail(f"{prefix}: id bukan UUID valid ({row.get('id')})")
        if row["id"] in ids:
            fail(f"{prefix}: id duplikat ({row['id']})")
        ids.add(row["id"])

        # slug
        slug = row.get("slug", "").strip()
        if not SLUG_RE.match(slug):
            fail(f"{prefix}: slug tidak valid (lowercase-hyphen) ({slug})")

        # name
        name = row.get("name", "").strip()
        if not name or name.startswith("["):
            fail(f"{prefix}: name kosong atau placeholder")
        if name in names:
            fail(f"{prefix}: name duplikat ({name})")
        names.add(name)

        # category
        cat = row.get("category", "").strip()
        if cat not in VALID_CATEGORIES:
            fail(f"{prefix}: category tidak valid ({cat})")

        # lat/lon
        try:
            lat = float(row["latitude"])
            lon = float(row["longitude"])
        except (ValueError, KeyError):
            fail(f"{prefix}: latitude/longitude bukan angka")
            lat, lon = None, None
        if lat is not None:
            if not (LAT_RANGE[0] <= lat <= LAT_RANGE[1]):
                fail(f"{prefix}: latitude {lat} di luar bbox Simeulue {LAT_RANGE}")
            if lat < 0:
                fail(f"{prefix}: latitude negatif (Simeulue di utara khatulistiwa)")
        if lon is not None:
            if not (LON_RANGE[0] <= lon <= LON_RANGE[1]):
                fail(f"{prefix}: longitude {lon} di luar bbox Simeulue {LON_RANGE}")

        # description
        desc = row.get("description", "").strip()
        if not desc or desc.startswith("["):
            fail(f"{prefix}: description kosong atau placeholder")
        if len(desc.split(".")) > 4:
            warn(f"{prefix}: description mungkin terlalu panjang (>3 kalimat)")

        # access_status
        acc = row.get("access_status", "").strip()
        if acc not in VALID_ACCESS:
            fail(f"{prefix}: access_status tidak valid ({acc})")

        # source
        src_url = row.get("source_url", "").strip()
        src_note = row.get("source_note", "").strip()
        if not src_url and not src_note:
            fail(f"{prefix}: source_url atau source_note wajib diisi")
        if src_url.startswith("[") or src_note.startswith("["):
            fail(f"{prefix}: source masih placeholder")

        # verified_by
        vb = row.get("verified_by", "").strip()
        if not vb or vb.startswith("["):
            fail(f"{prefix}: verified_by kosong atau placeholder")

        # verified_at ISO 8601
        va = row.get("verified_at", "").strip()
        if not is_iso8601(va):
            fail(f"{prefix}: verified_at bukan ISO 8601 ({va})")

        # verification_method
        vm = row.get("verification_method", "").strip()
        if vm not in VALID_METHODS:
            fail(f"{prefix}: verification_method tidak valid ({vm})")

        # opening_hours: null atau JSON valid
        oh = row.get("opening_hours", "").strip()
        if oh and oh.lower() != "null":
            try:
                json.loads(oh)
            except json.JSONDecodeError:
                fail(f"{prefix}: opening_hours bukan JSON valid ({oh})")

        # tags optional but must not be placeholder
        tags = row.get("tags", "").strip()
        if tags.startswith("["):
            fail(f"{prefix}: tags masih placeholder")

        # notes optional
        # (no validation)

    return ids, names


def validate_edges(dest_ids):
    path = os.path.join(VERIFIED, "travel_edges.csv")
    fields, rows = read_csv(path)
    if rows is None:
        return

    check_required_columns("travel_edges.csv", fields, [
        "from_id", "to_id", "mode", "duration_min", "verified_at", "source",
    ])

    if not rows:
        fail("travel_edges.csv: kosong (minimal 1 edge per destinasi)")
        return

    edges_by_dest = {d: 0 for d in dest_ids}
    for i, row in enumerate(rows, start=2):
        prefix = f"travel_edges.csv baris {i}"

        fid = row.get("from_id", "").strip()
        tid = row.get("to_id", "").strip()
        if fid not in dest_ids:
            fail(f"{prefix}: from_id tidak ada di destinations ({fid})")
        if tid not in dest_ids:
            fail(f"{prefix}: to_id tidak ada di destinations ({tid})")
        if fid == tid:
            fail(f"{prefix}: from_id == to_id (self-loop)")

        mode = row.get("mode", "").strip()
        if mode not in VALID_MODES:
            fail(f"{prefix}: mode tidak valid ({mode})")

        try:
            dur = int(row["duration_min"])
            if dur <= 0:
                fail(f"{prefix}: duration_min harus > 0")
        except (ValueError, KeyError):
            fail(f"{prefix}: duration_min bukan bilangan bulat")

        dist = row.get("distance_km", "").strip()
        if dist:
            try:
                d = float(dist)
                if d < 0:
                    fail(f"{prefix}: distance_km tidak boleh negatif")
            except ValueError:
                fail(f"{prefix}: distance_km bukan angka")

        va = row.get("verified_at", "").strip()
        if not is_iso8601(va):
            fail(f"{prefix}: verified_at bukan ISO 8601 ({va})")

        src = row.get("source", "").strip()
        if src not in VALID_EDGE_SOURCES:
            fail(f"{prefix}: source tidak valid ({src})")

        if fid in edges_by_dest:
            edges_by_dest[fid] += 1

    # Cek setiap destinasi punya minimal 1 edge
    for dest_id, count in edges_by_dest.items():
        if count == 0:
            fail(f"destinations: {dest_id} tidak memiliki edge (minimal 1)")

    if not errors:
        print(f"  travel_edges: {len(rows)} edge, semua destinasi memiliki >= 1 edge")


def validate_verification_log():
    path = os.path.join(VERIFIED, "verification_log.csv")
    if not os.path.exists(path):
        warn("verification_log.csv tidak ada (opsional tapi disarankan)")
        return
    fields, rows = read_csv(path)
    if not fields:
        return
    check_required_columns("verification_log.csv", fields, [
        "date", "verifier", "change",
    ])
    print(f"  verification_log: {len(rows)} entri")


def main():
    parser = argparse.ArgumentParser(description="Validasi dataset terverifikasi Simeulue Jejak")
    parser.add_argument("--scope", choices=["pilot", "full"], default="pilot",
                        help="pilot = tahap proposal (min 3), full = tahap akhir (min 8). Default: pilot")
    args = parser.parse_args()
    min_dest, max_dest = SCOPE_LIMITS[args.scope]
    print(f"=== Validasi Dataset Terverifikasi Simeulue Jejak (scope={args.scope}, {min_dest}-{max_dest} destinasi) ===\n")

    dest_ids, _ = validate_destinations(min_dest, max_dest)
    if dest_ids:
        print(f"  destinations: {len(dest_ids)} destinasi, id valid")
    validate_edges(dest_ids)
    validate_verification_log()

    print()
    if warnings:
        print("PERINGATAN:")
        for w in warnings:
            print(f"  - {w}")
        print()

    if errors:
        print(f"GAGAL: {len(errors)} kesalahan ditemukan:\n")
        for e in errors:
            print(f"  - {e}")
        print("\nPerbaiki sebelum import.")
        sys.exit(1)
    else:
        print("LULUS: dataset memenuhi aturan verifikasi.")
        sys.exit(0)


if __name__ == "__main__":
    main()
