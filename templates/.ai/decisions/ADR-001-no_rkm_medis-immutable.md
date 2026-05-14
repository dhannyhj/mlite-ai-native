# ADR-001: `no_rkm_medis` Bersifat Immutable

**Status:** Accepted  
**Tanggal:** 2026-05-13  
**Deciders:** Tim pengembang mLite

---

## Context

Nomor Rekam Medis (`no_rkm_medis`) adalah identitas utama pasien di seluruh sistem mLite.
Kolom ini digunakan sebagai foreign key di lebih dari 20 tabel, termasuk:
`reg_periksa`, `nota_jual`, `kamar_inap`, `bridging_sep`, `diagnosa_pasien`, dan banyak tabel lainnya.

Perubahan nilai `no_rkm_medis` pada tabel `pasien` akan menyebabkan:
- Seluruh FK yang merujuknya menjadi orphan (data yatim piatu)
- Rekam medis historis terputus dari data pasien
- Klaim BPJS yang sudah terkirim tidak bisa direkonsiliasi
- Laporan historis menjadi tidak akurat

## Decision

**Kolom `no_rkm_medis` bersifat IMMUTABLE** setelah pertama kali dibuat.

Konsekuensi operasional:
- Jika ada kesalahan input nomor RM → buat entri pasien baru, tandai yang lama sebagai duplikat (gunakan kolom `status`)
- Tidak boleh ada `UPDATE pasien SET no_rkm_medis = ...` di kode manapun
- Tidak boleh ada fitur "ganti nomor RM" tanpa proses migrasi data yang sudah di-ADR-kan terpisah

## Consequences

**Positif:**
- Integritas referensial seluruh rekam medis terjaga
- Data historis selalu bisa ditelusuri
- Klaim BPJS dan rekonsiliasi tidak akan corrupt

**Negatif:**
- Kesalahan input nomor RM memerlukan prosedur koreksi manual yang lebih kompleks
- Tidak ada auto-fix untuk duplikat nomor RM

## AI Rule

> Jangan pernah generate kode yang mengubah nilai `no_rkm_medis` di tabel `pasien`.  
> Jangan generate query `UPDATE pasien SET no_rkm_medis = ?` dalam kondisi apapun.  
> Jika user meminta fitur "ganti nomor RM" → jelaskan konsekuensi dan arahkan ke prosedur soft-merge.
