---
module: radiologi
last_updated: 2026-05-13
review_trigger: perubahan alur order/hasil radiologi, integrasi PACS/Orthanc, atau perubahan kasir
status: current
---

# Context: radiologi

## Lokasi
- Plugin: `plugins/radiologi/`
- Controller utama: `plugins/radiologi/Admin.php`
- View: `plugins/radiologi/view/`

## Fungsi Bisnis
Mengelola permintaan, proses, dan hasil pemeriksaan radiologi untuk pasien rawat jalan dan rawat inap.
Termasuk validasi sampel, input hasil, dan integrasi dengan billing kasir.

## Terminologi Operasional
- **permintaan_radiologi**: order/permintaan pemeriksaan radiologi per kunjungan.
- **noorder**: ID order radiologi, menghubungkan permintaan ke detail pemeriksaan.
- **hasil_radiologi**: output/referat hasil bacaan radiolog.
- **tgl_sampel / jam_sampel**: waktu validasi penerimaan permintaan.
- **tgl_hasil / jam_hasil**: waktu hasil siap.
- **type**: `ralan` (rawat jalan) atau `ranap` (rawat inap) — beda query.

## Dependensi Utama
- `rawat_jalan`, `rawat_inap` — sumber `no_rawat`
- `pasien` — data identitas pasien
- `kasir_rawat_jalan`, `kasir_rawat_inap` — radiologi ditagihkan ke nota_jual

## Tabel Utama
- `permintaan_radiologi` — order radiologi, FK ke `reg_periksa.no_rawat`
- `permintaan_pemeriksaan_radiologi` — detail jenis pemeriksaan per order (`noorder`)
- `reg_periksa` — referensi kunjungan (read-only dari radiologi)
- `pasien` — referensi data pasien (read-only dari radiologi)

## Used By
- `kasir_rawat_jalan`, `kasir_rawat_inap` — tagihan pemeriksaan radiologi
- `rawat_jalan`, `rawat_inap` — status pemeriksaan pasien
- `laporan` — rekap pemeriksaan radiologi

## Risk Level
- MEDIUM-HIGH

## Critical Rules
- `no_rawat` dari `reg_periksa` bersifat IMMUTABLE — jangan ubah relasi ini.
- Tidak boleh hard delete permintaan yang sudah divalidasi (tgl_sampel sudah terisi).
- Perubahan biaya/jenis pemeriksaan berdampak ke `nota_jual` — koordinasi dengan kasir.
- Integrasi PACS/Orthanc (`orthanc`, `mini_pacs`) berjalan paralel — jangan hapus data yang mungkin dirujuk viewer DICOM.

## Known Bugs / Traps
- Filter `type` (`ralan`/`ranap`) menentukan query berbeda; salah type = data tidak tampil.
- `noorder` harus unik per kunjungan — duplikasi noorder menyebabkan hasil radiologi tercampur.
