---
module: rawat_inap
last_updated: 2026-05-13
review_trigger: perubahan admisi, discharge, atau sinkronisasi billing ranap
status: current
---

# Context: rawat_inap

## Lokasi
- Plugin: `plugins/rawat_inap/`
- Controller utama: `plugins/rawat_inap/Admin.php`
- View: `plugins/rawat_inap/view/`

## Fungsi Bisnis
Mengelola alur rawat inap: admisi, layanan, monitoring, hingga pasien pulang.

## Terminologi Operasional
- Kunjungan: episode layanan pasien rawat inap.
- Billing: finalisasi biaya saat pasien pulang.
- Rekonsiliasi: pencocokan layanan klinis dan transaksi billing.

## Dependensi Utama
- `pasien`
- `kasir_rawat_inap`
- `farmasi`
- `laboratorium` dan `radiologi`

## Tabel Utama
- `reg_periksa`
- data kamar/rawat inap dan relasi billing

## Risk Level
- HIGH

## Critical Rules
- Kunjungan ranap harus terhubung ke pasien dan billing.
- Proses pulang pasien harus menjaga integritas data layanan.
