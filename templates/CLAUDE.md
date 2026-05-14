# CLAUDE.md - mLite (Template)

Jika ada `.ai/CURRENT-TASK.md`, baca itu dahulu.
Lalu baca context pack modul yang dikerjakan.

## Sistem
mLite adalah HIS berbasis PHP + MySQL dengan arsitektur plugin-based MVC.

## Urutan Baca Konteks (WAJIB)
1. `.ai/PRIORITY.md`
2. `.ai/CURRENT-TASK.md`
3. `.ai/rules/NEVER.md`
4. `.ai/context/[modul].context.md`

## Aturan Umum
- Gunakan soft delete untuk data klinis.
- Simpan response API eksternal untuk audit.
- Catat technical debt di luar scope.
