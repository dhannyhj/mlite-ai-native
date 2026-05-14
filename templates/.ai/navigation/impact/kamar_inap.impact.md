# Impact Map: kamar_inap

**Risk Level:** HIGH
**PK:** `no_rawat` (FK ke reg_periksa) + `tgl_masuk` + `kd_kamar`

## Plugin Terdampak
| Plugin | Jenis Akses | Catatan |
|---|---|---|
| rawat_inap | CRUD | data kamar selama perawatan |
| kasir_rawat_inap | READ | komponen biaya kamar di billing ranap |
| laporan | READ | laporan BOR (Bed Occupancy Rate) |

## Relasi Kritis
- `kamar_inap.no_rawat` → FK ke `reg_periksa`
- `kamar_inap.kd_kamar` → FK ke `kamar`
- Menjadi dasar perhitungan lama rawat inap dan biaya kamar di billing

## Business Impact
`kamar_inap` menyimpan **history kamar per kunjungan rawat inap**.
Data ini digunakan untuk billing harian kamar dan laporan BOR.
Inkonsistensi antara `kamar_inap` dan `kasir_rawat_inap` akan menyebabkan selisih tagihan yang sulit dilacak.

## Aturan Perubahan
- Sinkronkan perubahan alur kamar dengan modul `kasir_rawat_inap` agar tidak ada selisih billing.
- Perubahan perhitungan lama rawat wajib divalidasi terhadap laporan BOR.
- Hard delete record kamar yang sudah terbilling **DILARANG**.
- Perubahan struktur wajib ADR jika berdampak ke laporan akreditasi atau BPJS.
