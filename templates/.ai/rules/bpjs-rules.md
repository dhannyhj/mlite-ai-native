# BPJS Rules - mLite

## Plugin Integrasi BPJS
- `vclaim`
- `pcare`
- `bpjs_emr`
- `jkn_mobile`
- `jkn_mobile_fktp`
- `icare`

## Aturan Klaim Inti
1. Validasi eligibilitas peserta.
2. Buat/cek SEP sebelum proses klaim.
3. Pastikan data layanan sinkron dengan kunjungan (`reg_periksa`).
4. Simpan seluruh response API untuk audit dan troubleshooting.

## Aturan Data
- Nomor kartu dan identitas peserta harus tervalidasi.
- Diagnosa/tindakan wajib konsisten dengan pencatatan klinis.
- Jangan hardcode parameter fasyankes, endpoint, atau credential.

## Aturan Operasional
- Jika API BPJS gagal, proses harus bisa retry terkontrol.
- Jangan menutup kunjungan yang butuh klaim tanpa jejak status integrasi.
