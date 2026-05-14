---
module: vclaim
last_updated: 2026-05-13
review_trigger: perubahan flow SEP, eligibilitas, atau payload klaim
status: current
---

# Context: vclaim

## Lokasi
- Plugin: `plugins/vclaim/`
- Controller utama: `plugins/vclaim/Admin.php`
- View: `plugins/vclaim/view/`

## Fungsi Bisnis
Integrasi BPJS VClaim untuk proses eligibilitas, SEP, dan kebutuhan klaim terkait layanan.

## Terminologi Operasional
- Integrasi eksternal: komunikasi API BPJS.
- Kunjungan: referensi layanan dari `reg_periksa`.
- Billing: acuan transaksi yang perlu konsisten dengan status klaim.

## Dependensi Utama
- Data pasien dan kunjungan (`pasien`, `reg_periksa`)
- Data layanan klinis dan billing sesuai kebutuhan klaim

## Tabel Utama
- referensi utama: `pasien`, `reg_periksa`

## Risk Level
- CRITICAL

## Critical Rules
- Jangan proses klaim tanpa SEP valid.
- Simpan response API untuk audit.
