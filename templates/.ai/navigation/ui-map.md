# UI Map — mLite Admin Panel

> Peta halaman/fitur UI per plugin di admin panel.
> URL pattern: `/admin/[nama_plugin]/[method]`

---

## Navigasi Utama Admin Panel

```
Admin Panel (admin/index.php)
├── Dashboard              /admin/dashboard
├── Pasien & Pendaftaran
│   ├── Data Pasien        /admin/pasien
│   ├── Rawat Jalan        /admin/rawat_jalan
│   ├── Rawat Inap         /admin/rawat_inap
│   └── IGD                /admin/igd
├── Pemeriksaan Dokter
│   ├── Dokter Ralan       /admin/dokter_ralan
│   ├── Dokter Ranap       /admin/dokter_ranap
│   └── Dokter IGD         /admin/dokter_igd
├── Farmasi & Apotek
│   ├── Farmasi            /admin/farmasi
│   ├── Apotek Ralan       /admin/apotek_ralan
│   └── Apotek Ranap       /admin/apotek_ranap
├── Kasir & Billing
│   ├── Kasir Rawat Jalan  /admin/kasir_rawat_jalan
│   ├── Kasir Rawat Inap   /admin/kasir_rawat_inap
│   └── Keuangan           /admin/keuangan
├── Diagnostik
│   ├── Laboratorium       /admin/laboratorium
│   └── Radiologi          /admin/radiologi
├── BPJS
│   ├── VClaim             /admin/vclaim
│   ├── PCare              /admin/pcare
│   └── BPJS EMR           /admin/bpjs_emr
├── Satu Sehat             /admin/satu_sehat
├── Laporan                /admin/laporan
├── Master Data            /admin/master
└── Settings               /admin/settings
```

---

## Entry Points per Plugin

### rawat_jalan
| Method | URL | Fungsi |
|--------|-----|--------|
| `index` | `/admin/rawat_jalan` | Daftar antrian/kunjungan hari ini |
| `daftar` | `/admin/rawat_jalan/daftar` | Registrasi kunjungan baru |
| `detail` | `/admin/rawat_jalan/detail` | Detail kunjungan pasien |

### rawat_inap
| Method | URL | Fungsi |
|--------|-----|--------|
| `index` | `/admin/rawat_inap` | Daftar pasien rawat inap aktif |
| `admisi` | `/admin/rawat_inap/admisi` | Proses admisi pasien |
| `kamar` | `/admin/rawat_inap/kamar` | Manajemen kamar |

### kasir_rawat_jalan
| Method | URL | Fungsi |
|--------|-----|--------|
| `index` | `/admin/kasir_rawat_jalan` | Antrian kasir ralan |
| `bayar` | `/admin/kasir_rawat_jalan/bayar` | Proses pembayaran |
| `nota` | `/admin/kasir_rawat_jalan/nota` | Cetak nota |

### vclaim
| Method | URL | Fungsi |
|--------|-----|--------|
| `index` | `/admin/vclaim` | Dashboard VClaim |
| `sep` | `/admin/vclaim/sep` | Buat/cari SEP |
| `klaim` | `/admin/vclaim/klaim` | Submit klaim |

### laporan
| Method | URL | Fungsi |
|--------|-----|--------|
| `index` | `/admin/laporan` | Pilihan jenis laporan |
| `harian` | `/admin/laporan/harian` | Laporan harian kunjungan |
| `kasir` | `/admin/laporan/kasir` | Laporan kasir/billing |

---

## Aturan UI

- **Tidak ada business logic di view** — semua di controller (`Admin.php`)
- **Form POST** selalu ke method yang sama atau method `simpan`/`proses`
- **AJAX endpoint** gunakan method dengan prefix `ajax_` atau `get_` 
- **Print/export** gunakan method `cetak`, `export_excel`, `export_pdf`
- **Redirect setelah POST** wajib (PRG pattern) untuk mencegah double-submit
- Views disimpan di `plugins/[nama]/view/` (bukan `views/` — cek plugin aktual)
