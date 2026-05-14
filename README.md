# mlite-ai-native

Reusable AI-Native package untuk mLite 6.x.x.

## What Is This

Paket ini menambahkan lapisan pengetahuan AI ke instalasi mLite yang sudah ada, agar asisten AI memahami konteks modul, batas domain, dan aturan implementasi dengan lebih akurat.

Paket ini memasang:
- Instruksi AI di level repo.
- Knowledge layer di folder .ai.
- README.ai.md untuk plugin prioritas.
- Script generate dan update index AI.
- Installer lintas platform dengan mode dry-run, backup, dan verifikasi pasca-install.

Paket ini tidak melakukan:
- Perubahan source code core mLite.
- Perubahan schema database.
- Instalasi plugin fitur baru.

## Operational Model

- Development terpisah dari repo mLite.
- Saat instalasi, artifact disalin dan digabung ke root repo mLite target.

## Requirements

### Wajib
- Repo mLite target sudah ada dan valid (memiliki file index.php di root). Lihat [github.com/basoro/mlite](https://github.com/basoro/mlite) untuk detail mLite.
- PHP CLI tersedia untuk generate index pasca-install.

### Opsional
- GitHub Copilot atau AI assistant lain yang membaca instruksi repo.

## Compatibility Matrix

| Target | Status | Keterangan |
|---|---|---|
| mLite 6.3.0 | Tested | Baseline referensi paket |
| mLite 6.x.x lain | Expected | Umumnya kompatibel, tetap lakukan dry-run dulu |
| mLite di luar 6.x.x | Not Supported | Belum jadi target resmi |

## Distribution

- Primary: Git repository.
- Secondary: Release ZIP.

## Install

### 1. Quick Start
1. Siapkan repo mLite target.
2. Clone atau download repo mlite-ai-native.
3. Jalankan installer sesuai OS.
4. Pilih generate index sekarang atau manual setelah install selesai.
5. Lakukan verifikasi file hasil instalasi.

### 2. Commands

Windows (path eksplisit):

```cmd
installer\install.bat C:\webapps\mLite-6.3.0
```

Windows (interaktif, auto-detect dulu):

```cmd
installer\install.bat
```

Unix/Linux/macOS (path eksplisit):

```bash
sh installer/install.sh /path/to/mLite
```

Unix/Linux/macOS (interaktif, auto-detect dulu):

```bash
sh installer/install.sh
```

### 3. Dry-Run (Sangat Direkomendasikan)

Windows:

```cmd
installer\install.bat C:\webapps\mLite-6.3.0 --dry-run
```

Unix/Linux/macOS:

```bash
sh installer/install.sh /path/to/mLite --dry-run
```

Dry-run menampilkan preview file yang akan di-backup dan di-install tanpa mengubah target.

### 4. Backup Behavior

Saat install nyata, file yang tertimpa dibackup otomatis ke folder:

```text
<mLite-root>/.ai-backup/<timestamp>/
```

## Post-Install

Jika saat prompt Anda memilih manual, jalankan:

```bash
php <mLite-root>/tools/generate-ai-index.php
```

Script ini menghasilkan index AI di:
- .ai/index/modules.json
- .ai/index/tables.json
- .ai/index/tables-critical.json
- .ai/index/impact-map.json

Index ini dipakai untuk retrieval context yang lebih presisi.

## Verification Checklist

Minimal pastikan semua poin berikut ada setelah install:
- .github/copilot-instructions.md
- CLAUDE.md
- tools/generate-ai-index.php
- tools/update-ai-index.php
- Folder .ai/context berisi minimal 17 file context.
- Folder plugins memiliki minimal 13 file README.ai.md.

Jika salah satu poin gagal, anggap instalasi belum valid.

### Kenapa hanya 17 context?

Angka 17 bukan batas maksimum — ini adalah jumlah minimum yang wajib ada dari paket ini.

Pendekatan yang diambil adalah **proporsional dengan risiko dan kompleksitas**, bukan meratakan semua modul. Context pack dibuat hanya untuk modul yang memenuhi salah satu kriteria berikut:
- Intensitas perubahan tinggi berdasarkan histori commit repo mLite 6.x (hotspot aktif).
- Batas domain klinis yang kritis dan rentan salah (pasien, billing, klinis).
- Integrasi eksternal dengan kontrak ketat (BPJS, Satu Sehat).

Modul yang sederhana, stabil, atau tidak punya aturan bisnis kompleks sengaja tidak diberi context pack — karena menambah context yang tidak dipakai hanya meningkatkan beban maintenance tanpa menambah akurasi AI.

Jika instalasi Anda memiliki modul tambahan yang kompleks, Anda bisa menambahkan context pack baru menggunakan template di `.ai/context/_template.context.md`.

### Kenapa hanya 13 README.ai.md?

Prinsipnya sama: **hanya plugin yang high-impact dan sering menjadi area perubahan aktif** yang diberi README.ai.md dalam paket ini.

Ke-13 plugin ini dipilih berdasarkan:
- Frekuensi perubahan tertinggi di histori git mLite 6.3.0.
- Risiko konsekuensi jika AI salah memahami batas domain (farmasi, vclaim, bpjs_emr, settings).
- Keberadaan alur bisnis non-trivial yang perlu dieksplisitkan ke AI.

Plugin yang tidak masuk daftar bukan berarti tidak penting — artinya cukup dikelola dengan README.md biasa untuk sekarang. Anda bisa menambahkan README.ai.md sendiri untuk plugin lain yang relevan di instalasi spesifik Anda.

## Troubleshooting

### Target bukan root mLite
Gejala: error index.php tidak ditemukan.
Solusi: pastikan path yang diberikan adalah root mLite, bukan subfolder plugin atau admin.

### PHP CLI tidak tersedia
Gejala: perintah php gagal saat generate index.
Solusi: install/aktifkan PHP CLI lalu jalankan ulang generate-ai-index.php.

### File hasil install tidak lengkap
Gejala: verifikasi context/README.ai tidak lolos.
Solusi: jalankan dry-run dulu, cek output source path, lalu jalankan install nyata ulang.

### Ingin rollback cepat
Gejala: ingin kembali ke kondisi sebelum install.
Solusi: gunakan file backup di folder .ai-backup timestamp terakhir.

## Governance

- ADR wajib untuk perubahan asumsi inti (struktur template, policy kompatibilitas, format context atau rules, model distribusi).
- Perubahan rutin atau contoh tidak wajib ADR.
