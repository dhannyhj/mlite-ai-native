# mLite - Copilot Instructions (Template)

## Sistem
mLite adalah HIS (Hospital Information System) berbasis PHP plugin-based MVC.
Stack: PHP 7.4+, MySQL. Entry: index.php (site), admin/index.php (admin panel).

## URUTAN BACA KONTEKS
1. `.ai/PRIORITY.md`
2. `.ai/CURRENT-TASK.md` (jika ada)
3. `.ai/rules/NEVER.md`
4. `.ai/context/[modul].context.md`
5. `.ai/architecture/system-layers.md` (fitur baru)

## Pantangan Ringkas
- Jangan hard delete tabel klinis.
- Jangan bypass validasi integrasi eksternal.
- Jangan modifikasi core `systems/lib/` untuk kebutuhan satu plugin.
