# Flow Map - mLite HIS

## Rawat Jalan
1. Verifikasi/registrasi pasien.
2. Buat kunjungan (`reg_periksa`).
3. Pemeriksaan dokter rawat jalan.
4. Order penunjang (lab/radiologi) bila perlu.
5. Resep ke farmasi/apotek ralan.
6. Finalisasi kasir rawat jalan.

## Rawat Inap
1. Registrasi/admisi pasien.
2. Penempatan kamar dan monitoring layanan.
3. Tindakan klinis + order penunjang.
4. Konsumsi obat via farmasi/apotek ranap.
5. Finalisasi billing kasir rawat inap saat pulang.

## Farmasi
1. Terima order/resep.
2. Validasi stok obat.
3. Proses dispensing/racikan.
4. Serah obat dan update stok.

## BPJS / VClaim
1. Cek eligibilitas peserta.
2. Buat/validasi SEP.
3. Sinkron data layanan.
4. Simpan response API untuk audit.

## Laboratorium
1. Terima order dari layanan klinis.
2. Proses pemeriksaan.
3. Publikasikan hasil ke workflow klinis.

## Radiologi
1. Terima order radiologi.
2. Proses pemeriksaan dan pencatatan hasil.
3. Integrasi hasil ke layanan klinis/laporan.
