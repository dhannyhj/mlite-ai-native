---
module: rawat_jalan
last_updated: 2026-05-13
review_trigger: perubahan alur pendaftaran kunjungan atau integrasi kasir/BPJS
status: current
---

# Context: rawat_jalan

## Lokasi
- Plugin: `plugins/rawat_jalan/`
- Controller utama: `plugins/rawat_jalan/Admin.php`
- View: `plugins/rawat_jalan/view/`

## Fungsi Bisnis
Mengelola alur layanan rawat jalan dari registrasi sampai siap billing/rujukan integrasi.

## Terminologi Operasional
- Kunjungan: data layanan pasien di rawat jalan.
- Billing: finalisasi biaya layanan kunjungan.
- Integrasi eksternal: sinkronisasi data BPJS/Satu Sehat sesuai kebutuhan.

## Dependensi Utama
- `pasien`
- `kasir_rawat_jalan`
- `vclaim`
- `laboratorium` dan `radiologi`

## Tabel Utama
- `reg_periksa`
- relasi ke `pasien`, dokter, dan kasir rawat jalan

## Risk Level
- HIGH

## Critical Rules
- `no_rawat` harus konsisten dari registrasi sampai billing.
- Perubahan status layanan harus dapat ditelusuri.
