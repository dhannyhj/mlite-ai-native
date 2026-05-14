# AI README - bpjs_emr

## Fungsi
Bridging BPJS EMR/FHIR: mapping klinis dan penyusunan payload integrasi.

## File Kunci
- `Admin.php`
- `view/admin/mapping.html`
- `view/admin/response.html`

## Dependensi
- Data klinis dari modul layanan.
- Referensi kode ICD/SNOMED dan aturan API BPJS EMR.

## Hindari
- Mengubah payload mapping tanpa validasi kontrak API.
- Mengabaikan logging response integrasi.
