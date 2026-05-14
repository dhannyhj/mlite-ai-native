---
module: laboratorium
last_updated: 2026-05-13
review_trigger: perubahan order pemeriksaan, hasil, atau integrasi laporan klinis
status: current
---

# Context: laboratorium

## Lokasi
- Plugin: `plugins/laboratorium/`
- Controller utama: `plugins/laboratorium/Admin.php`
- View: `plugins/laboratorium/view/`

## Fungsi Bisnis
Mengelola order, proses, dan hasil pemeriksaan laboratorium untuk layanan klinis.

## Terminologi Operasional
- Kunjungan: referensi order dan hasil pemeriksaan.
- Integrasi internal: hasil laboratorium dikonsumsi modul klinis dan laporan.

## Dependensi Utama
- `rawat_jalan`, `rawat_inap`, `igd`
- `laporan`

## Tabel Utama
- data order dan hasil laboratorium terkait kunjungan

## Risk Level
- MEDIUM-HIGH

## Critical Rules
- Hasil pemeriksaan harus terhubung ke kunjungan pasien yang benar.
- Perubahan format hasil harus mempertimbangkan modul laporan.
