# Impact Map: master_obat

**Risk Level:** HIGH
**PK:** `kode_brng`

## Plugin Terdampak
| Plugin | Jenis Akses | Catatan |
|---|---|---|
| farmasi | CRUD | master obat dan BHP |
| apotek_ralan | READ/WRITE | dispensing obat rawat jalan |
| apotek_ranap | READ/WRITE | dispensing obat rawat inap |
| inventaris | READ/WRITE | stok dan mutasi inventaris |
| kasir_rawat_jalan | READ | komponen biaya obat |
| kasir_rawat_inap | READ | komponen biaya obat ranap |

## Relasi Kritis
- `master_obat.kode_brng` → FK di tabel resep, transaksi farmasi, dan inventaris
- Referensi ke `databarang` untuk integrasi stok
- Digunakan sebagai acuan harga dan satuan di semua alur dispensing

## Business Impact
`master_obat` adalah **referensi item farmasi** seluruh sistem.
Nonaktifasi atau penghapusan `kode_brng` yang masih aktif di resep/transaksi akan merusak konsistensi stok dan billing farmasi.
Perubahan satuan atau harga satuan berdampak ke seluruh transaksi aktif.

## Aturan Perubahan
- Jangan hapus `kode_brng` yang masih memiliki relasi aktif di resep atau transaksi — gunakan status nonaktif.
- Perubahan harga satuan harus mempertimbangkan dampak ke billing yang sudah terbuat.
- Penambahan kolom wajib divalidasi terhadap modul farmasi, apotek, dan inventaris.
- Sync antara `master_obat` dan `databarang` harus dijaga konsistensinya.
