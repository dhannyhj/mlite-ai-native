---
module: bpjs
last_updated: 2026-05-13
updated_by: ai-generator
status: current
review_trigger: perubahan API BPJS (VClaim/PCare/EMR), perubahan alur SEP, atau update regulasi klaim
---

# Context: BPJS (Integrasi)

## Terminologi Operasional
- **SEP** — Surat Eligibilitas Peserta: dokumen wajib BPJS sebelum pelayanan/klaim
- **VClaim** — API BPJS untuk klaim rawat jalan & rawat inap (FKRTL)
- **PCare** — API BPJS untuk pelayanan primer FKTP (klinik, puskesmas)
- **INA-CBGs** — sistem tarif rawat inap BPJS; grouping diagnosa + tindakan
- **Eligibilitas** — status keaktifan kepesertaan JKN pasien; dicek via API sebelum pelayanan
- **Bridging** — mekanisme integrasi antara SIM RS dan sistem BPJS

## Lokasi Plugin
| Plugin | Path | Fungsi |
|--------|------|--------|
| `vclaim` | `plugins/vclaim/` | Klaim ralan & ranap, SEP, rujukan, FKRTL |
| `pcare` | `plugins/pcare/` | Pelayanan primer FKTP, kapitasi, non-kapitasi |
| `bpjs_emr` | `plugins/bpjs_emr/` | Bridging EMR ke BPJS, sinkronisasi data klinis |
| `jkn_mobile` | `plugins/jkn_mobile/` | JKN Mobile untuk RS (FKRTL) |
| `jkn_mobile_fktp` | `plugins/jkn_mobile_fktp/` | JKN Mobile untuk FKTP |
| `icare` | `plugins/icare/` | ICare — verifikasi eligibilitas peserta di RS |

> Untuk detail alur vclaim: lihat `vclaim.context.md`
> Untuk detail satu sehat: lihat `satu_sehat.context.md`

## Tabel Utama
| Tabel | Fungsi |
|-------|--------|
| `bridging_sep` | Penyimpanan data SEP yang sudah dibuat |
| `sep` | Nomor SEP per kunjungan |
| `bridging_diagnosa` | Mapping diagnosa ICD-10 ke format BPJS |
| `ref_diagnosa` | Referensi master diagnosa ICD-10 |
| `ref_tindakan` | Referensi master tindakan ICD-9-CM |

## Dependensi Utama
- `pasien` — identitas peserta (NIK, nomor BPJS)
- `reg_periksa` — data kunjungan yang diklaim
- `dokter` — DPJP yang menangani
- `rawat_jalan` / `rawat_inap` — sumber data pelayanan

## Alur Klaim Wajib
```
1. Cek eligibilitas peserta (API BPJS)
2. Buat SEP (Surat Eligibilitas Peserta)
3. Proses pelayanan klinis
4. Input diagnosa ICD-10 + tindakan ICD-9-CM (wajib valid)
5. Grouping INA-CBGs (rawat inap)
6. Submit klaim
7. Simpan response klaim (sukses maupun gagal)
```

## Risk Level
**HIGH** — Kesalahan klaim berdampak ke pendapatan fasyankes dan audit BPJS.

## Critical Rules
- SEP WAJIB dibuat sebelum klaim apapun — tidak bisa dilewati
- Diagnosa utama WAJIB diisi dengan kode ICD-10 yang valid
- Nomor kartu BPJS HARUS 13 digit
- Kode fasyankes dari Settings database — JANGAN hardcode
- SELALU simpan response API (sukses & error) ke tabel log
- Error handling wajib ada — API BPJS bisa down kapan saja
- Gunakan sandbox/testing mode BPJS saat development

## Known Bugs / Traps
- Timeout API BPJS tidak konsisten — selalu implementasi retry dengan backoff
- Response error BPJS terkadang statusCode 200 tapi isi body adalah error — cek isi response, bukan hanya HTTP status
- Credential BPJS (username, password, konsID) ada di Settings — beda untuk staging dan production

## Related ADR
- ADR-001: no_rkm_medis immutable (data pasien basis eligibilitas)
- ADR-002: no_rawat immutable (basis nomor klaim)

## Known Analysis Results
| Pertanyaan yang Pernah Diinvestigasi | Kesimpulan | Tanggal |
|--------------------------------------|------------|---------|
| Apakah vclaim dan pcare bisa dipakai bersamaan? | Ya, tapi tergantung jenis fasyankes (FKTP vs FKRTL) | 2026-05-13 |
