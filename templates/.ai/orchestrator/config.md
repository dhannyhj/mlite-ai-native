# AI Orchestrator Config — mLite

> File ini mendefinisikan strategi loading context dan retrieval untuk agent AI.
> Dibaca oleh AI saat melakukan navigasi atau task yang melibatkan banyak modul.

## Priority Context Loading

Urutan ini wajib diikuti di setiap sesi development. Stop jika sudah cukup untuk task.

### Selalu (task apapun)
1. `.ai/rules/NEVER.md` — pantangan mutlak
2. `.ai/rules/ALWAYS.md` — kewajiban mutlak

### Sebelum coding
3. `.ai/context/[modul].context.md` — briefing modul yang dikerjakan
4. `plugins/[modul]/README.ai.md` — detail plugin spesifik (jika ada)

### Hanya jika diperlukan
5. `.ai/navigation/module-map.md` — task melibatkan >1 modul
6. `.ai/navigation/db-map.md` — ada perubahan database
7. `.ai/navigation/impact/[tabel].impact.md` — tabel kritis terdampak
8. `.ai/navigation/service-map.md` — task menyangkut integrasi eksternal
9. `.ai/decisions/INDEX.md` — cek ADR yang relevan
10. `.ai/glossary.md` — istilah domain tidak familiar

## Retrieval Strategy

| Kebutuhan | Tool | File |
|-----------|------|------|
| Modul yang relevan | `#file` | `.ai/index/modules.json` |
| Tabel kritis + FK | `#file` | `.ai/index/tables-critical.json` |
| Dampak perubahan tabel | `#file` | `.ai/navigation/impact/[tabel].impact.md` |
| Business rules | `#file` | `.ai/rules/NEVER.md` + `ALWAYS.md` |
| Alur bisnis | `#file` | `.ai/navigation/flow-map.md` |
| ADR ringkas | `#file` | `.ai/decisions/INDEX.md` |
| Pola implementasi serupa | `#codebase` | semantic search |
| Fungsi spesifik di plugin | `#codebase` | semantic search |

## Coding Constraints (Enforced)

- **Sebelum modifikasi database:** cek `NEVER.md` + `tables-critical.json`
- **Sebelum refactor modul HIGH coupling:** deklarasi SCOPE LOCK + cek `module-map.md`
- **Setelah perubahan arsitektur:** update context pack modul terdampak
- **Keputusan desain baru (>1 modul):** buat ADR baru di `.ai/decisions/`

## Index Staleness Check

Cek `_meta.generated_at` di setiap file `.ai/index/*.json`:
- Jika > 7 hari → jalankan: `php tools/update-ai-index.php --force`
- Jika index tidak ada → jalankan: `php tools/generate-ai-index.php`

Context pack staleness: cek field `status` di frontmatter:
- `current` → bisa dipercaya
- `needs-review` → verifikasi ke kode aktual
- `stale` → baca kode aktual, abaikan context pack

## Scope Lock Protocol

Wajib dideklarasikan sebelum refactor apapun:
```
SCOPE LOCK:
- File yang boleh dimodifikasi: [list spesifik]
- Method yang boleh diubah: [list spesifik]
- Tabel yang boleh terdampak: [list, atau "TIDAK ADA"]
- Yang TIDAK BOLEH disentuh: [list]
```

Temuan di luar scope → catat di `CURRENT-TASK.md` bagian "Technical Debt" → JANGAN langsung perbaiki.
