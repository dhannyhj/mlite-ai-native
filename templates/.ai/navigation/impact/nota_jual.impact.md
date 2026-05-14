# Impact Map: nota_jual

**Risk Level:** CRITICAL
**PK:** `nota_jual`

## Plugin Terdampak
| Plugin | Jenis Akses | Catatan |
|---|---|---|
| kasir_rawat_jalan | CRUD | pembuatan nota kunjungan ralan |
| kasir_rawat_inap | CRUD | pembuatan nota kunjungan ranap |
| keuangan | READ | laporan keuangan dan rekap penerimaan |
| laporan | READ | laporan billing dan statistik pendapatan |
| vclaim | READ | rekonsiliasi klaim BPJS per kunjungan |

## Relasi Kritis
- `nota_jual.nota_jual` → FK ke `detail_nota_jual` (breakdown item tagihan)
- Relasi tidak langsung ke `reg_periksa` via nomor kunjungan di data billing
- Digunakan sebagai dasar rekonsiliasi BPJS dan laporan kasir harian

## Business Impact
`nota_jual` adalah **rekap seluruh tagihan layanan** mLite.
Perubahan struktur atau data tanpa jejak audit akan merusak laporan kasir, rekon BPJS, dan laporan keuangan secara bersamaan.
Konsistensi antara `nota_jual` dan `detail_nota_jual` kritis untuk akurasi billing.

## Aturan Perubahan
- Jangan modifikasi langsung tanpa tracing ke laporan kasir dan rekonsiliasi BPJS.
- Perubahan struktur tabel wajib ADR.
- Setiap void/koreksi nota harus menggunakan mekanisme yang ada (bukan direct delete).
- Hard delete **DILARANG** untuk nota yang sudah terkait laporan atau klaim BPJS.
