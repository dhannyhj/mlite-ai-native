# Impact Map: reg_periksa

**Risk Level:** CRITICAL
**PK:** `no_rawat`

## Plugin Terdampak
| Plugin | Jenis Akses | Catatan |
|---|---|---|
| rawat_jalan | CRUD | registrasi kunjungan ralan |
| rawat_inap | CRUD | registrasi kunjungan ranap |
| igd | CRUD | registrasi kunjungan IGD |
| operasi | READ/WRITE | data operasi per kunjungan |
| kasir_rawat_jalan | READ | billing kunjungan ralan |
| kasir_rawat_inap | READ | billing kunjungan ranap |
| vclaim | READ | SEP dan klaim BPJS |
| bpjs_emr | READ | bridging EMR BPJS |
| satu_sehat | READ | sinkronisasi kunjungan |
| laporan | READ | laporan harian dan statistik |
| laboratorium | READ | order dan hasil lab |
| radiologi | READ | order radiologi |
| farmasi | READ | resep per kunjungan |
| dokter_ralan | READ | catatan dokter ralan |
| dokter_ranap | READ | catatan dokter ranap |
| jasa_medis | READ | jasa medis per kunjungan |

## Relasi Kritis
- `reg_periksa.no_rawat` → FK di >30 tabel downstream
- `reg_periksa.no_rkm_medis` → FK ke `pasien`
- Setiap episode layanan (lab, farmasi, billing, tindakan) referensikan `no_rawat`

## Business Impact
`reg_periksa` adalah **backbone rekam medis** mLite.
Setiap kunjungan pasien terhubung ke tabel ini.
Kehilangan atau perubahan `no_rawat` akan merusak laporan harian, tagihan kasir, klaim BPJS, dan hasil lab secara bersamaan.

## Aturan Perubahan
- `no_rawat` **IMMUTABLE** — tidak boleh di-rename atau diubah formatnya.
- Hard delete **DILARANG** — gunakan soft delete (status='Batal'/'Sudah Pulang').
- Penambahan kolom wajib ADR jika berdampak ke integrasi BPJS atau Satu Sehat.
- Perubahan query yang melibatkan `reg_periksa` wajib trace ke laporan dan billing.
