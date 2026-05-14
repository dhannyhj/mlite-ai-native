# ADR-002: `no_rawat` Bersifat Immutable

**Status:** Accepted  
**Tanggal:** 2026-05-13  
**Deciders:** Tim pengembang mLite

---

## Context

Nomor Rawat (`no_rawat`) adalah primary key tabel `reg_periksa` — tabel inti yang merekam setiap kunjungan pasien.
Kolom ini digunakan sebagai foreign key di lebih dari 30 tabel downstream, termasuk:
- Billing: `nota_jual`, `detail_nota_jual`, `transaksi_kasir`
- BPJS: `bridging_sep`, `sep`, data klaim VClaim
- Klinis: `diagnosa_pasien`, `resep_obat`, `hasil_laboratorium`, `tindakan_operasi`
- Satu Sehat: data encounter yang sudah dikirim ke API Kemenkes
- Laporan: seluruh laporan harian dan rekap bulanan

Format `no_rawat` adalah nomor urut dengan komponen tanggal dan poli (contoh: `2026-05-13/RJ001`).
Sekali kunjungan terbuat, nomor ini melekat permanen di seluruh rekam medis kunjungan tersebut.

## Decision

**Kolom `no_rawat` bersifat IMMUTABLE** setelah kunjungan terdaftar.

Konsekuensi operasional:
- Tidak ada operasi `UPDATE reg_periksa SET no_rawat = ...` yang diperbolehkan
- Pembatalan kunjungan menggunakan soft delete: `UPDATE reg_periksa SET status_bayar = 'batal'` atau `status = 0`
- Tidak ada "ganti nomor rawat" — jika salah input, batalkan dan buat kunjungan baru

## Consequences

**Positif:**
- Integritas referensial 30+ tabel terjaga
- Data klaim BPJS yang sudah terkirim bisa direkonsiliasi
- Laporan historis tetap akurat

**Negatif:**
- Kunjungan yang salah input harus dibatalkan dan dibuat ulang
- Tidak ada auto-correction untuk nomor rawat yang salah

## AI Rule

> Jangan pernah generate kode yang mengubah nilai `no_rawat` di tabel `reg_periksa`.  
> Untuk pembatalan kunjungan: gunakan soft delete (update status/flag), bukan DELETE atau UPDATE no_rawat.  
> Referensi ke `no_rawat` dari tabel lain adalah immutable FK — jangan pernah update FK tersebut.
