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
1. Siapkan repo mLite target.
2. Jalankan installer dari repo ini.
3. Verifikasi `.ai/`, `.github/copilot-instructions.md`, `CLAUDE.md`, dan scripts terpasang.

## Governance
- ADR wajib hanya untuk perubahan asumsi inti (struktur template, policy kompatibilitas, format context/rules, model distribusi).
- Perubahan rutin/contoh tidak wajib ADR.
