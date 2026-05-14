# ADR-003: Kebijakan Soft Delete untuk Tabel Klinis

**Status:** Accepted  
**Tanggal:** 2026-05-13  
**Deciders:** Tim pengembang mLite

---

## Context

Data klinis di mLite (rekam medis, kunjungan, transaksi) tidak boleh dihapus permanen karena:
1. **Regulasi** — rekam medis wajib disimpan minimal 5 tahun (Permenkes 24/2022)
2. **Audit BPJS** — klaim yang sudah diajukan harus bisa direkonsiliasi ke data asli
3. **Referential integrity** — hard delete pada tabel dengan FK aktif menyebabkan orphan data
4. **Laporan historis** — penghapusan data mengubah laporan masa lalu yang sudah final

Masalah yang terjadi sebelumnya: developer membuat fitur "hapus kunjungan" menggunakan `DELETE FROM reg_periksa` yang menyebabkan orphan data di `nota_jual` dan klaim BPJS tidak bisa direkonsiliasi.

## Decision

**Semua tabel klinis dan transaksional menggunakan soft delete**, bukan hard delete.

Implementasi soft delete:
- Tabel klinis: gunakan kolom `status` (nilai 0 = nonaktif/batal, 1 = aktif)
- Tabel transaksi: gunakan kolom `status_bayar` atau field status yang sudah ada
- Query SELECT selalu tambahkan filter `WHERE status = 1` (atau kondisi aktif yang relevan)
- Tidak ada `DELETE FROM` pada tabel yang memiliki data historis atau FK downstream

**Tabel yang wajib soft delete (tidak boleh hard delete):**
| Tabel | Kolom Status | Nilai Nonaktif |
|-------|-------------|----------------|
| `pasien` | `status` | 0 |
| `reg_periksa` | `status_bayar` / `status` | 'batal' / 0 |
| `nota_jual` | `status` | 0 |
| `master_obat` / `databarang` | `status` | 0 |
| `dokter` | `status` | 0 |
| `poliklinik` | `status` | 0 |

**Hard delete diperbolehkan hanya untuk:**
- Tabel konfigurasi sementara (session, temp data)
- Tabel log/audit setelah periode retensi terlewati (dengan persetujuan admin)
- Data yang tidak pernah punya FK (pure lookup tanpa relasi historis)

## Consequences

**Positif:**
- Rekam medis historis selalu bisa direkonstruksi
- Audit BPJS tidak akan menemukan data yang "hilang"
- Laporan historis tetap konsisten

**Negatif:**
- Query perlu selalu menyertakan filter status — risiko lupa filter dan tampilkan data nonaktif
- Storage bertumbuh karena data lama tidak dihapus

## AI Rule

> Jangan pernah generate `DELETE FROM pasien`, `DELETE FROM reg_periksa`, atau `DELETE FROM nota_jual`.  
> Untuk "hapus" data klinis: generate `UPDATE [tabel] SET status = 0 WHERE [kondisi]`.  
> Jika user meminta fitur hapus data klinis → implementasikan sebagai soft delete dan jelaskan alasannya.
