# ADR-004: Arsitektur Plugin — Extend di Plugin, Jangan Modifikasi Core

**Status:** Accepted  
**Tanggal:** 2026-05-13  
**Deciders:** Tim pengembang mLite

---

## Context

mLite menggunakan plugin-based MVC dimana setiap fitur adalah sebuah plugin mandiri di folder `plugins/`.
Core framework ada di `systems/lib/` dan dipakai oleh semua 53+ plugin secara bersamaan.

Masalah yang terjadi sebelumnya:
- Developer memodifikasi `systems/lib/Router.php` untuk kebutuhan satu plugin, menyebabkan routing plugin lain rusak
- Developer menambahkan method ke `systems/AdminModule.php` yang conflict dengan method plugin lain
- Perubahan di core tanpa pemahaman lengkap menyebabkan regression yang sulit di-debug

## Decision

**Aturan utama: Extend di plugin, jangan modifikasi `systems/lib/`.**

Implementasi:
1. Setiap plugin extends `AdminModule` — tambahkan method baru di class plugin, bukan di base class
2. Jika butuh shared utility → buat file helper di `plugins/[nama]/helpers/` atau `systems/functions.php` (dengan diskusi tim)
3. Jika butuh mengubah behavior routing → gunakan hook/filter yang sudah disediakan, atau buat plugin middleware baru
4. Perubahan ke `systems/lib/` wajib mendapat review dari minimal 2 developer dan ADR sendiri

**Struktur plugin yang wajib diikuti:**
```
plugins/nama_plugin/
├── Admin.php         ← Controller (class NamaPlugin extends AdminModule)
├── Info.php          ← Metadata plugin (nama, deskripsi, versi)
├── view/             ← Folder view (bukan views/)
│   ├── index.php
│   └── form.php
└── README.ai.md      ← AI context doc
```

**Yang TIDAK boleh dilakukan:**
- Memodifikasi `systems/lib/Router.php`, `systems/lib/ModulesCollection.php`, `systems/AdminModule.php` untuk kebutuhan satu plugin
- Menambahkan dependency antar plugin secara langsung (plugin A import class dari plugin B)
- Menyimpan state/data di `$_SESSION` dengan key yang konflik dengan plugin lain

**Cara berbagi data antar plugin yang benar:**
- Lewat database (tabel yang di-share)
- Lewat parameter URL/POST
- Lewat shared helper di `systems/functions.php` (harus generic, bukan plugin-specific)

## Consequences

**Positif:**
- Perubahan di satu plugin tidak bisa merusak plugin lain
- Core framework stabil dan mudah di-upgrade
- Setiap plugin bisa di-test secara independen

**Negatif:**
- Ada duplikasi kode kecil di beberapa plugin untuk hal yang mirip
- Butuh disiplin ekstra untuk tidak "jalan pintas" lewat modifikasi core

## AI Rule

> Jangan pernah generate kode yang memodifikasi file di `systems/lib/` untuk kebutuhan satu plugin.  
> Jika perlu tambah fitur: extend di class plugin (`Admin.php`), bukan di `AdminModule.php`.  
> Dependency antar plugin harus lewat database atau parameter, bukan lewat `new PluginLain()` di dalam plugin.  
> Jika ada kebutuhan perubahan core → dokumentasikan sebagai technical debt dan buat ADR baru.
