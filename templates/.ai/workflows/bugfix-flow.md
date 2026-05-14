# Workflow: Bugfix

## Proses
1. Identifikasi modul terdampak.
2. Baca `.ai/context/[modul].context.md` — perhatikan Known Bugs.
3. Gunakan `#codebase` untuk cari implementasi aktual.
4. Investigasi root cause dulu — tunjukkan temuan.
5. Fix tanpa mengubah public interface modul.
6. Dokumentasikan bug di context pack jika terasa sistemik.
