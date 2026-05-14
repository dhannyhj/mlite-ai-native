# DB Rules - mLite HIS

## Tabel Prioritas Kritis
- `pasien` (identitas pasien lintas layanan)
- `reg_periksa` (kunci kunjungan klinis)
- `nota_jual` (transaksi billing)
- `master_obat` (master stok farmasi)

## Aturan Perubahan
- Perubahan struktur tabel kritis wajib ADR.
- Hindari perubahan key utama pada tabel klinis dan kunjungan.
- Gunakan soft delete untuk data klinis historis.

## Aturan Query
- Query modul harus konsisten dengan boundary domain.
- Hindari query lintas domain yang bypass alur layanan.
- Optimalkan query laporan tanpa mengorbankan akurasi medis-finansial.
