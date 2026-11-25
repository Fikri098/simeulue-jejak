#!/usr/bin/env python3
"""Konversi dataset terverifikasi (CSV) menjadi SQL seed.

Jalankan dari root project setelah validasi lulus:
    python scripts/csv_to_seed.py

Output: supabase/seeds/0002_verified_seed.sql
"""
import csv
import json
import os
import re
import uuid

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VERIFIED = os.path.join(ROOT, "data", "verified")
OUTPUT = os.path.join(ROOT, "supabase", "seeds", "0002_verified_seed.sql")

VALID_CATEGORIES = {"alam", "pantai", "budaya", "sejarah", "kuliner", "lainnya"}
ACCESS_MAP = {
    "terbuka": "terbuka",
    "bermusim": "bermusim",
    "perlu_panduan": "perluPanduan",
    "akses_terbatas": "aksesTerbatas",
    "ditutup": "ditutup",
}


def sql_str(value):
    if value is None or value == "":
        return "NULL"
    return "'" + str(value).replace("'", "''") + "'"


def read_csv(name):
    path = os.path.join(VERIFIED, name)
    with open(path, newline="", encoding="utf-8-sig") as f:
        return list(csv.DictReader(f))


def escape_json(value):
    if not value or value.strip().lower() == "null":
        return None
    try:
        json.loads(value)
        return value.strip()
    except json.JSONDecodeError:
        return None


def main():
    dests = read_csv("destinations.csv")
    edges = read_csv("travel_edges.csv")

    lines = []
    lines.append("-- Seed dataset terverifikasi Simeulue Jejak")
    lines.append("-- Dihasilkan oleh scripts/csv_to_seed.py")
    lines.append("-- JANGAN edit manual; ubah CSV lalu jalankan ulang.")
    lines.append("")
    lines.append("BEGIN;")
    lines.append("")

    # destinations
    lines.append("-- Destinasi terverifikasi")
    for d in dests:
        oh = escape_json(d.get("opening_hours", ""))
        oh_sql = f"'{oh}'::jsonb" if oh else "NULL"
        tags = [t.strip() for t in d.get("tags", "").split(";") if t.strip()]
        # tags disimpan via destination_tags terpisah
        lines.append(
            "INSERT INTO destinations ("
            "id, slug, name, description, category, latitude, longitude, "
            "opening_hours, price_range, contact, access_status, "
            "source_url, source_note, verified_at, "
            "version, is_active, updated_at"
            ") VALUES ("
            f"{sql_str(d['id'])}, "
            f"{sql_str(d['slug'])}, "
            f"{sql_str(d['name'])}, "
            f"{sql_str(d['description'])}, "
            f"{sql_str(d['category'])}, "
            f"{d['latitude']}, "
            f"{d['longitude']}, "
            f"{oh_sql}, "
            f"{sql_str(d.get('price_range'))}, "
            f"{sql_str(d.get('contact'))}, "
            f"{sql_str(ACCESS_MAP.get(d['access_status'], d['access_status']))}, "
            f"{sql_str(d.get('source_url'))}, "
            f"{sql_str(d.get('source_note'))}, "
            f"{sql_str(d['verified_at'])}::timestamptz, "
            f"1, TRUE, "
            f"{sql_str(d['verified_at'])}::timestamptz"
            ") ON CONFLICT (id) DO UPDATE SET "
            "name = EXCLUDED.name, "
            "description = EXCLUDED.description, "
            "category = EXCLUDED.category, "
            "latitude = EXCLUDED.latitude, "
            "longitude = EXCLUDED.longitude, "
            "opening_hours = EXCLUDED.opening_hours, "
            "price_range = EXCLUDED.price_range, "
            "contact = EXCLUDED.contact, "
            "access_status = EXCLUDED.access_status, "
            "source_url = EXCLUDED.source_url, "
            "source_note = EXCLUDED.source_note, "
            "verified_at = EXCLUDED.verified_at, "
            "is_active = EXCLUDED.is_active, "
            "updated_at = EXCLUDED.updated_at;"
        )

    lines.append("")

    # destination_tags
    lines.append("-- Tag destinasi")
    for d in dests:
        tags = [t.strip() for t in d.get("tags", "").split(";") if t.strip()]
        for tag in tags:
            lines.append(
                f"INSERT INTO destination_tags (destination_id, tag) "
                f"VALUES ({sql_str(d['id'])}, {sql_str(tag)}) "
                f"ON CONFLICT DO NOTHING;"
            )

    lines.append("")

    # travel_edges
    lines.append("-- Edge perjalanan terverifikasi")
    for e in edges:
        lines.append(
            "INSERT INTO travel_edges (from_id, to_id, mode, duration_min, distance_km, verified_at, source, notes) "
            "VALUES ("
            f"{sql_str(e['from_id'])}, "
            f"{sql_str(e['to_id'])}, "
            f"{sql_str(e['mode'])}, "
            f"{e['duration_min']}, "
            f"{e.get('distance_km') or 'NULL'}, "
            f"{sql_str(e['verified_at'])}::timestamptz, "
            f"{sql_str(e['source'])}, "
            f"{sql_str(e.get('notes'))}"
            ") ON CONFLICT DO NOTHING;"
        )

    lines.append("")
    # Tidak ada aksi terhadap sync_metadata: tabel itu milik Drift lokal, bukan Supabase.
    lines.append("")
    lines.append("COMMIT;")
    lines.append("")

    os.makedirs(os.path.dirname(OUTPUT), exist_ok=True)
    with open(OUTPUT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))

    print(f"Seed SQL ditulis ke: {OUTPUT}")
    print(f"  {len(dests)} destinasi, {len(edges)} edge")


if __name__ == "__main__":
    main()
