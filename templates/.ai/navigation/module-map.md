# Module Map - mLite

## Dependensi Operasional Utama
`pasien` -> `rawat_jalan` -> `kasir_rawat_jalan` -> `laporan`

`pasien` -> `rawat_inap` -> `kasir_rawat_inap` -> `laporan`

`rawat_jalan`/`rawat_inap` -> `vclaim` (BPJS flow)

`rawat_jalan`/`rawat_inap` -> `farmasi` -> `apotek_ralan`/`apotek_ranap`

`rawat_jalan`/`rawat_inap` -> `laboratorium` / `radiologi`

## Coupling Ringkas
| Modul | Coupling | Catatan |
|---|---|---|
| pasien | High | dipakai hampir seluruh modul klinis |
| rawat_jalan | High | titik awal mayoritas kunjungan |
| rawat_inap | High | terkait billing, tindakan, BPJS |
| farmasi | Medium-High | bergantung pada alur resep |
| kasir_rawat_jalan | High | bergantung data klinis dan tarif |
| kasir_rawat_inap | High | terhubung kuat ke discharge dan billing |
| vclaim | High | integrasi eksternal kontrak ketat |
| satu_sehat | High | integrasi pemerintah + validasi terminologi |
| laboratorium | Medium | dependensi order klinis |
| laporan | Medium | read-heavy lintas modul |
