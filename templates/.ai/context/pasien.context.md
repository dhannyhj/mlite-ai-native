---
module: pasien
last_updated: 2026-05-13
review_trigger: perubahan alur registrasi pasien atau key identitas pasien
status: current
---

# Context: pasien

## Lokasi
- Plugin: `plugins/pasien/`
- Controller utama: `plugins/pasien/Admin.php`
- View: `plugins/pasien/view/`

## Fungsi Bisnis
Master identitas pasien untuk seluruh layanan klinis dan billing.

## Terminologi Operasional
- Pasien: subjek layanan klinis.
- Kunjungan: episode layanan pasien pada unit tertentu.

## Dependensi Utama
- Digunakan oleh modul klinis, billing, diagnostik, dan integrasi eksternal.

## Tabel Utama
- `pasien`
- relasi ke `reg_periksa`

## Risk Level
- CRITICAL

## Critical Rules
- `no_rkm_medis` tidak boleh diubah.
- Hindari hard delete data pasien historis.
