# mlite-ai-native

Reusable AI-Native package untuk mLite 6.x.x.

## Scope
- Menyediakan template knowledge layer (`.ai/`), instruction files, scripts, dan installer.
- Tidak membawa source code core plugin mLite.

## Operational Model
- Dev repo ini terpisah dari repo mLite (`dev separate`).
- Saat instalasi ke user, artifact digabung ke root repo mLite target (`install merged into mLite root`).

## Support Matrix
- Resmi mendukung mLite 6.x.x.
- Baseline referensi awal: mLite 6.3.0.

## Distribution
- Primary: Git repository.
- Secondary: Release ZIP.

## Quick Start (WIP)
1. Siapkan repo mLite target yang sudah ada.
2. Clone atau download `mlite-ai-native` di folder mana saja.
3. Jalankan installer.
4. Jika path mLite tidak diberikan, installer akan mencoba auto-detect lalu meminta input interaktif bila masih belum ketemu.
5. Setelah file disalin, installer akan menanyakan apakah index mau digenerate sekarang atau nanti manual.
6. Verifikasi `.ai/`, `.github/copilot-instructions.md`, `CLAUDE.md`, dan scripts terpasang.

## Install Examples
- Windows: `installer\install.bat C:\webapps\mLite-6.3.0`
- Windows interaktif: `installer\install.bat`
- Unix/Linux/macOS: `sh installer/install.sh /path/to/mLite`
- Unix/Linux/macOS interaktif: `sh installer/install.sh`

## Governance
- ADR wajib hanya untuk perubahan asumsi inti (struktur template, policy kompatibilitas, format context/rules, model distribusi).
- Perubahan rutin/contoh tidak wajib ADR.
