---
module: farmasi
last_updated: 2026-05-13
review_trigger: perubahan alur resep, stok, atau integrasi apotek
status: current
---

# Context: farmasi

## Lokasi
- Plugin: `plugins/farmasi/`
- Controller utama: `plugins/farmasi/Admin.php`
- View: `plugins/farmasi/view/`

## Fungsi Bisnis
Mengelola resep, dispensing obat, dan sinkronisasi stok farmasi.

## Terminologi Operasional
- Order layanan: permintaan obat dari kunjungan klinis.
- Billing: komponen biaya obat yang masuk transaksi kasir.

## Dependensi Utama
- `rawat_jalan` dan `rawat_inap`
- `apotek_ralan` dan `apotek_ranap`

## Tabel Utama
- `master_obat`
- tabel resep/transaksi obat

## Risk Level
- HIGH

## Critical Rules
- Stok tidak boleh berubah tanpa transaksi valid.
- Alur farmasi harus konsisten dengan order layanan klinis.
