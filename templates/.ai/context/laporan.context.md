---
module: laporan
last_updated: 2026-05-13
review_trigger: perubahan query agregasi atau sumber data lintas modul
status: current
---

# Context: laporan

## Lokasi
- Plugin: `plugins/laporan/`
- Controller utama: `plugins/laporan/Admin.php`
- View: `plugins/laporan/view/`

## Fungsi Bisnis
Menyediakan laporan operasional klinis, billing, dan statistik layanan dari berbagai modul.

## Terminologi Operasional
- Rekonsiliasi: kesesuaian data klinis, billing, dan integrasi.
- Kunjungan: unit dasar agregasi sebagian besar laporan layanan.

## Dependensi Utama
- `pasien`, `rawat_jalan`, `rawat_inap`, `kasir_rawat_jalan`, `kasir_rawat_inap`
- `vclaim`, `laboratorium`, `radiologi`

## Tabel Utama
- agregasi dari tabel kunjungan, transaksi billing, dan hasil layanan

## Risk Level
- HIGH

## Critical Rules
- Akurasi laporan bergantung konsistensi data modul sumber.
- Hindari perubahan query yang memutus rekonsiliasi klinis-finansial.
