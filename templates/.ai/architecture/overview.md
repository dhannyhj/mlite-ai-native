# Architecture Overview - mLite 6.3.0

## Ringkasan Sistem
mLite adalah Hospital Information System (HIS) berbasis PHP + MySQL dengan arsitektur plugin-based.
Repository ini memiliki 53 plugin aktif dan 231 tabel database.

## Entry Points
- `index.php` untuk site/front-facing pages.
- `admin/index.php` untuk panel admin dan mayoritas workflow operasional.

## Routing dan Plugin Loading
- URL admin: `/admin/nama_plugin/method`.
- Routing di-handle oleh `systems/lib/Router.php`.
- Koleksi plugin dikelola oleh `systems/lib/ModulesCollection.php`.

## Anatomi Umum Plugin Nyata
Kebanyakan plugin mengikuti pola:
- `plugins/[nama]/Admin.php`
- `plugins/[nama]/Info.php`
- `plugins/[nama]/view/`

Sebagian plugin memiliki file tambahan domain-spesifik, misal `Site.php`, `Kyc.php`, atau folder `src/`.

## Prinsip Fase 1
- Dokumentasi harus markdown-first, ringkas, dan operasional.
- Jangan ubah business logic.
- Jangan menambah automation, parser, MCP, atau semantic engine.
