---
module: bpjs_emr
last_updated: 2026-05-14
review_trigger: perubahan payload FHIR, mapping ICD/SNOMED, atau flow bridging BPJS-EMR
status: current
---

# Context: bpjs_emr

## Lokasi
- Plugin: `plugins/bpjs_emr/`
- Controller utama: `plugins/bpjs_emr/Admin.php`
- View: `plugins/bpjs_emr/view/admin/`

## Fungsi Bisnis
Bridging data klinis ke format BPJS EMR/FHIR, termasuk mapping kode klinis dan payload integrasi.

## Terminologi Operasional
- Mapping klinis: pemetaan ICD/SNOMED dan elemen payload lain.
- FHIR payload: struktur data yang dikirim ke endpoint integrasi.

## Dependensi Utama
- Data layanan dari modul klinis (rawat jalan/inap/IGD)
- Integrasi BPJS dan referensi kode terminologi

## Tabel Utama
- tabel mapping ICD/SNOMED dan log response integrasi

## Risk Level
- CRITICAL

## Critical Rules
- Jangan ubah struktur payload tanpa validasi kontrak API.
- Simpan response API untuk audit dan troubleshooting.
