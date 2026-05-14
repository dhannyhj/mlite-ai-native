# Impact Map: pasien

**Risk Level:** CRITICAL
**PK:** `no_rkm_medis`

## Plugin Terdampak
| Plugin | Jenis Akses | Catatan |
|---|---|---|
| pasien | CRUD | pemilik data master pasien |
| rawat_jalan | READ | registrasi kunjungan |
| rawat_inap | READ | admisi rawat inap |
| igd | READ | registrasi IGD |
| kasir_rawat_jalan | READ | billing kunjungan |
| kasir_rawat_inap | READ | billing ranap |
| vclaim | READ | eligibilitas dan SEP BPJS |
| pcare | READ | kunjungan FKTP |
| bpjs_emr | READ | bridging rekam medis BPJS |
| satu_sehat | READ | sinkronisasi ke Kemenkes |
| laporan | READ | agregasi statistik pasien |
| wagateway | READ | notifikasi WhatsApp |

## Relasi Kritis
- `pasien.no_rkm_medis` → FK di `reg_periksa` (basis seluruh kunjungan)
- `pasien.no_rkm_medis` → FK tidak langsung ke tabel billing via `reg_periksa`

## Business Impact
Tabel `pasien` adalah **identitas tunggal** seluruh sistem klinis.
Perubahan pada `no_rkm_medis` akan memutus relasi >20 tabel downstream secara serentak.
Tidak ada recovery otomatis — kerusakan akan terlihat di billing, BPJS, dan laporan secara bersamaan.

## Aturan Perubahan
- `no_rkm_medis` **IMMUTABLE** — tidak boleh diubah dalam kondisi apapun.
- Hard delete **DILARANG** — gunakan soft delete (status=0).
- Penambahan kolom baru wajib ADR jika berdampak ke integrasi eksternal (BPJS, Satu Sehat).
- Perubahan format nomor RM wajib validasi lintas seluruh plugin terdampak.
