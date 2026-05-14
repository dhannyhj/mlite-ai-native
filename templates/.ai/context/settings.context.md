---
module: settings
last_updated: 2026-05-14
review_trigger: perubahan konfigurasi global, tab pengaturan plugin, atau kontrol akses admin
status: current
---

# Context: settings

## Lokasi
- Plugin: `plugins/settings/`
- Controller utama: `plugins/settings/Admin.php`
- View: `plugins/settings/view/admin/`

## Fungsi Bisnis
Pusat konfigurasi aplikasi dan pengaturan plugin, termasuk guard akses admin untuk menu sensitif.

## Terminologi Operasional
- Pengaturan global: konfigurasi yang berdampak ke banyak modul.
- Pengaturan plugin: form setting lintas plugin melalui menu settings.

## Dependensi Utama
- Modul admin dan sistem otorisasi pengguna
- Konfigurasi aplikasi (`config.php`, tabel settings terkait)

## Tabel Utama
- tabel konfigurasi aplikasi dan parameter plugin

## Risk Level
- HIGH

## Critical Rules
- Perubahan setting harus mempertahankan backward compatibility nilai lama.
- Akses pengaturan sensitif wajib dibatasi role admin.
