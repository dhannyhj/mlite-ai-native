# Anti-Patterns - mLite HIS

## Database
- Hard delete pada data klinis historis (`pasien`, `reg_periksa`).
- Rename key utama klinis (`no_rkm_medis`, `no_rawat`).
- Ubah tabel kasir/BPJS tanpa tracing dampak laporan dan rekonsiliasi.

## Plugin Architecture
- Menaruh business logic berat di file `view/`.
- Mengubah `systems/lib/` untuk kebutuhan satu plugin tanpa keputusan arsitektur.
- Membuat coupling langsung plugin-ke-plugin tanpa boundary jelas.

## Integrasi Eksternal
- Klaim BPJS tanpa SEP valid.
- Tidak menyimpan response API BPJS/Satu Sehat.
- Hardcode credential API dalam source plugin.

## Workflow Engineering
- Refactor lintas banyak modul tanpa scope lock.
- Perbaikan technical debt di luar task aktif tanpa konfirmasi.
