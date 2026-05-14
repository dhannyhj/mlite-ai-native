# AI README: laporan

## Fungsi
Modul pelaporan operasional mLite. Menyediakan laporan klinis, billing, statistik kunjungan, dan rekap BPJS dari agregasi data seluruh modul. Bersifat **read-only** — tidak boleh memodifikasi data.

## File Utama
- `Admin.php` — controller utama, berisi method per jenis laporan
- `view/` — template laporan (HTML, print-friendly)

## Tabel yang Digunakan (Baca Saja)
- `reg_periksa` — data kunjungan (sumber utama laporan harian)
- `pasien` — identitas pasien
- `nota_jual` — data billing/tagihan
- `bridging_sep` / `sep` — data BPJS untuk laporan klaim
- Tabel agregasi dari modul: laboratorium, radiologi, farmasi

## Dependency Plugin
- `rawat_jalan`, `rawat_inap`, `igd` — data kunjungan
- `kasir_rawat_jalan`, `kasir_rawat_inap` — data billing
- `vclaim` — data klaim BPJS
- `laboratorium`, `radiologi` — data penunjang

## Jangan Modifikasi
- Tidak boleh ada `INSERT`, `UPDATE`, `DELETE` di modul laporan — read-only
- Tidak boleh mengubah struktur tabel sumber yang dipakai laporan tanpa cek dampak ke semua query di sini
- Query agregasi besar harus dioptimasi sebelum dipakai di production (cek EXPLAIN)

## Flow Utama
1. User pilih jenis laporan dan rentang tanggal
2. Controller build query agregasi dari tabel sumber yang relevan
3. View render hasil laporan (layar atau print)
4. Export opsional ke Excel/PDF

## Jenis Laporan Utama
- Laporan harian kunjungan (rawat jalan, rawat inap, IGD)
- Laporan kasir / penerimaan harian
- Laporan klaim BPJS dan rekonsiliasi
- Laporan statistik penyakit (ICD-10)
- Laporan utilisasi kamar (BOR)

## Context Pack
Lihat `.ai/context/laporan.context.md` untuk detail rules dan known bugs.
