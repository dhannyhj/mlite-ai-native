---
module: master
last_updated: 2026-05-13
updated_by: ai-generator
status: current
review_trigger: penambahan tabel referensi baru, perubahan struktur poliklinik/dokter/kamar, atau perubahan alur master data
---

# Context: master

## Terminologi Operasional
- **Master Data** — data referensi yang dipakai modul lain; bersifat konfigurasi, bukan transaksi
- **Poliklinik** — unit pelayanan rawat jalan per spesialisasi; kode: `kd_poli`
- **Bangsal** — unit rawat inap; kode: `kd_bangsal`
- **Kamar** — kamar rawat inap di dalam bangsal; kode: `kd_kamar`
- **Penjab** — penjamin tagihan (umum, BPJS, asuransi swasta)
- **Tarif** — biaya pelayanan per jenis tindakan/poliklinik

## Lokasi Plugin
- Plugin: `plugins/master/`
- Controller utama: `plugins/master/Admin.php`
- View: `plugins/master/view/`

## Fungsi Bisnis
Modul master mengelola semua data referensi yang menjadi fondasi modul klinis dan billing. Tanpa master data yang benar, seluruh alur pelayanan dari pendaftaran hingga klaim BPJS tidak bisa berjalan.

## Tabel Utama
| Tabel | PK | Fungsi |
|-------|-----|--------|
| `poliklinik` | `kd_poli` | Daftar poliklinik/spesialisasi |
| `dokter` | `kd_dokter` | Data dokter dan DPJP |
| `bangsal` | `kd_bangsal` | Unit rawat inap |
| `kamar` | `kd_kamar` | Kamar rawat inap per bangsal |
| `penjab` | `kd_pj` | Data penjamin (umum, BPJS, asuransi) |
| `master_obat` | `kode_brng` | Master obat & barang farmasi |
| `ref_diagnosa` | `kode` | Referensi ICD-10 |
| `ref_tindakan` | `kode` | Referensi ICD-9-CM |
| `biaya_registrasi` | `kd_poli, kd_pj` | Tarif pendaftaran per poli dan penjamin |

## Dependensi Utama
Modul master adalah *upstream* — tidak bergantung ke modul lain.
Yang bergantung ke master: **semua modul klinis, billing, BPJS, farmasi**.

## Risk Level
**HIGH** — Kesalahan atau penghapusan master data menyebabkan error di seluruh sistem.

## Critical Rules
- **JANGAN hapus** data master yang masih dipakai di transaksi aktif (pasien, reg_periksa, nota_jual)
- Gunakan `status = 0` (nonaktif) untuk menonaktifkan tanpa menghapus
- Penambahan kode ICD-10/ICD-9-CM harus sesuai referensi resmi WHO/BPJS
- `kd_poli`, `kd_dokter`, `kd_bangsal` adalah foreign key di puluhan tabel — ubah dengan hati-hati
- Perubahan tarif (`biaya_registrasi`) berdampak ke billing real-time

## Known Bugs / Traps
- Dokter yang dinonaktifkan bisa masih muncul di jadwal — cek semua tabel jadwal dokter
- Poliklinik yang dihapus dari master tapi masih ada di `reg_periksa` menyebabkan JOIN null

## Related ADR
- ADR-001: no_rkm_medis immutable (FK ke master pasien)
- ADR-003: soft delete policy berlaku untuk semua tabel master

## Known Analysis Results
| Pertanyaan yang Pernah Diinvestigasi | Kesimpulan | Tanggal |
|--------------------------------------|------------|---------|
| Apakah master_obat sama dengan databarang? | `databarang` adalah alias/view tabel yang sama, keduanya merujuk inventaris obat | 2026-05-13 |
