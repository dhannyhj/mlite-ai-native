# Workflow: Refactor

## SCOPE LOCK (WAJIB dideklarasikan dulu)
```
SCOPE LOCK:
- File yang boleh dimodifikasi: [list file spesifik]
- Method/function yang boleh diubah: [list method]
- Tabel yang boleh terdampak: [list tabel atau "TIDAK ADA"]
- Yang TIDAK BOLEH disentuh: [list]
```

## Proses
1. Deklarasikan SCOPE LOCK eksplisit.
2. Baca `.ai/navigation/module-map.md` — pahami coupling.
3. Jalankan `impact_analysis` via `.ai/navigation/impact/[tabel].impact.md`.
4. Cek `.ai/rules/NEVER.md` — pastikan refactor tidak melanggar.
5. Refactor satu hal sekaligus.
6. Pastikan output/return value public method tidak berubah.
7. Temuan di luar scope → catat di CURRENT-TASK.md "Technical Debt", jangan langsung perbaiki.
