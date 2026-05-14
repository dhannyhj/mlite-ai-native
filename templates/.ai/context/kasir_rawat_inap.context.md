---
module: kasir_rawat_inap
last_updated: 2026-05-13
review_trigger: perubahan perhitungan biaya ranap atau proses pasien pulang
status: current
---

# Context: kasir_rawat_inap

## Lokasi
- Plugin: `plugins/kasir_rawat_inap/`
- Controller utama: `plugins/kasir_rawat_inap/Admin.php`
- View: `plugins/kasir_rawat_inap/view/`

## Fungsi Bisnis
Finalisasi tagihan rawat inap berdasarkan seluruh komponen layanan selama perawatan.

## Terminologi Operasional
- Kunjungan: episode rawat inap yang ditutup saat pasien pulang.
- Rekonsiliasi: pencocokan transaksi dengan layanan rawat inap.

## Dependensi Utama
- `rawat_inap`
- data layanan klinis, farmasi, laboratorium, radiologi

## Tabel Utama
- `nota_jual`
- relasi ke `reg_periksa` dan data layanan ranap

## Risk Level
- HIGH

## Critical Rules
- Pastikan alur discharge sinkron dengan final billing.
- Hindari perubahan yang membuat laporan kasir tidak konsisten.
