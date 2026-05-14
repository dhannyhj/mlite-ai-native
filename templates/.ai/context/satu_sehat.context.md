---
module: satu_sehat
last_updated: 2026-05-13
review_trigger: perubahan mapping terminologi klinis atau payload sinkronisasi
status: current
---

# Context: satu_sehat

## Lokasi
- Plugin: `plugins/satu_sehat/`
- Controller utama: `plugins/satu_sehat/Admin.php`
- View: `plugins/satu_sehat/view/`

## Fungsi Bisnis
Sinkronisasi data layanan kesehatan mLite ke ekosistem SATUSEHAT sesuai kontrak integrasi.

## Terminologi Operasional
- Integrasi eksternal: komunikasi API SATUSEHAT.
- Kunjungan: sumber data layanan klinis yang disinkronkan.

## Dependensi Utama
- Data klinis dari layanan utama.
- Terminologi diagnosa/tindakan yang valid.

## Tabel Utama
- referensi utama: data pasien dan data kunjungan layanan

## Risk Level
- CRITICAL

## Critical Rules
- Validasi ICD-10/ICD-9-CM sebelum kirim data.
- Perhatikan consent dan keamanan data pasien.
