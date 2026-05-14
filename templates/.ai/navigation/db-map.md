# DB Map - mLite (231 Tables)

## Tabel Kritis

### `pasien`
- Key utama identitas pasien: `no_rkm_medis`.
- Dipakai lintas rawat jalan, rawat inap, IGD, lab, radiologi, billing, BPJS.

### `reg_periksa`
- Key kunjungan: `no_rawat`.
- Hub inti antara layanan klinis, billing, dan integrasi BPJS.

### `nota_jual`
- Kunci transaksi kasir.
- Berdampak ke kasir, keuangan, laporan, dan rekonsiliasi klaim tertentu.

### `master_obat`
- Master item obat/farmasi.
- Dipakai farmasi, apotek, inventaris.

## Aturan Dampak
- Perubahan struktur tabel kritis wajib ADR.
- Perubahan field key wajib analisis dampak modul klinis + billing + integrasi.
- Hindari hard delete untuk data klinis historis.
