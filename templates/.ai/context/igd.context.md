---
module: igd
last_updated: 2026-05-13
review_trigger: perubahan triase, registrasi IGD, atau transisi ke rawat inap
status: current
---

# Context: igd

## Lokasi
- Plugin: `plugins/igd/`
- Controller utama: `plugins/igd/Admin.php`
- View: `plugins/igd/view/`

## Fungsi Bisnis
Mengelola alur layanan Instalasi Gawat Darurat termasuk triase dan tindak lanjut layanan.

## Terminologi Operasional
- Kunjungan: episode layanan IGD.
- Integrasi internal: transisi ke rawat inap/rawat jalan bila diperlukan.

## Dependensi Utama
- `pasien`
- `rawat_inap` dan `rawat_jalan`

## Tabel Utama
- referensi utama: data pasien dan kunjungan IGD

## Risk Level
- HIGH

## Critical Rules
- Data IGD harus tetap sinkron dengan identitas pasien dan kunjungan.
- Perubahan status pasien IGD harus jelas untuk alur klinis berikutnya.
