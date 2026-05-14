# Bounded Contexts - mLite

## Clinical Care
- Modul: `rawat_jalan`, `rawat_inap`, `igd`, `operasi`, `dokter_ralan`, `dokter_ranap`
- Entitas utama: pasien, registrasi kunjungan, tindakan klinis
- Tabel kritis: `pasien`, `reg_periksa`

## Pharmacy
- Modul: `farmasi`, `apotek_ralan`, `apotek_ranap`
- Entitas utama: obat, resep, stok
- Tabel kritis: `master_obat`, tabel resep

## Billing and Finance
- Modul: `kasir_rawat_jalan`, `kasir_rawat_inap`, `keuangan`
- Entitas utama: tagihan, nota, pembayaran
- Tabel kritis: `nota_jual` dan tabel transaksi kasir

## Integration - BPJS
- Modul: `vclaim`, `pcare`, `bpjs_emr`, `jkn_mobile`, `jkn_mobile_fktp`, `icare`
- Kontrak utama: eligibilitas peserta, pembuatan SEP, jejak response API

## Integration - Satu Sehat
- Modul: `satu_sehat`
- Kontrak utama: validasi ICD-10/ICD-9-CM, consent, sinkronisasi data klinis

## Supporting Diagnostics
- Modul: `laboratorium`, `radiologi`, `orthanc`, `mini_pacs`
- Konteks: layanan penunjang klinis, hasil pemeriksaan, pelaporan
