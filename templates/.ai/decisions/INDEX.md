# ADR Index

Daftar ini menjaga jejak keputusan arsitektur tetap ringkas dan mudah dicari AI.
Tambahkan satu baris setiap kali ADR baru dibuat. Format: `| ADR-NNN | Topik singkat | Status |`

| ADR | Topik | Status | Tanggal |
|---|---|---|---|
| ADR-000 | Template keputusan arsitektur | Active | — |
| ADR-001 | `no_rkm_medis` bersifat IMMUTABLE — tidak boleh diubah setelah dibuat | Accepted | 2026-05-13 |
| ADR-002 | `no_rawat` bersifat IMMUTABLE — nomor kunjungan rekam medis permanen | Accepted | 2026-05-13 |
| ADR-003 | Soft delete wajib untuk tabel klinis — tidak boleh hard delete | Accepted | 2026-05-13 |
| ADR-004 | Plugin architecture — extend di plugin, jangan modifikasi `systems/lib/` | Accepted | 2026-05-13 |

## Status yang Dipakai
- **Proposed** — sedang diusulkan, belum final.
- **Active** — berlaku, semua keputusan harus mengikuti ini.
- **Superseded** — digantikan ADR lain (cantumkan nomor penggantinya).
- **Deprecated** — tidak lagi relevan.

## Cara Menambah ADR
1. Salin `.ai/decisions/ADR-000-template.md` → `ADR-NNN-topik-singkat.md`
2. Isi semua bagian template.
3. Tambahkan satu baris di tabel di atas.
4. Commit bersama kode yang berkaitan.
