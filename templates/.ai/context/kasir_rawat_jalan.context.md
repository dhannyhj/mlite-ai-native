---
module: kasir_rawat_jalan
last_updated: 2026-05-13
review_trigger: perubahan perhitungan biaya atau finalisasi pembayaran rawat jalan
status: current
---

# Context: kasir_rawat_jalan

## Lokasi
- Plugin: `plugins/kasir_rawat_jalan/`
- Controller utama: `plugins/kasir_rawat_jalan/Admin.php`
- View: `plugins/kasir_rawat_jalan/view/`

## Fungsi Bisnis
Finalisasi billing kunjungan rawat jalan berdasarkan layanan yang tercatat.

## Terminologi Operasional
- Kunjungan: episode layanan yang akan ditagihkan.
- Rekonsiliasi: sinkronisasi transaksi kasir dengan data layanan.

## Dependensi Utama
- `rawat_jalan`
- data layanan klinis dan farmasi terkait kunjungan

## Tabel Utama
- `nota_jual`
- relasi ke `reg_periksa`

## Risk Level
- HIGH

## Critical Rules
- Perubahan billing harus tetap rekonsiliabel pada laporan.
- Jangan putuskan relasi antara kunjungan dan transaksi kasir.
