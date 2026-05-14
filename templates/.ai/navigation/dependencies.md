# Dependencies Map — mLite

> Peta ketergantungan lengkap per plugin.
> Untuk dependency antar domain: lihat `module-map.md`.
> Untuk dependency tabel: lihat `db-map.md` dan `.ai/index/tables-critical.json`.

---

## Legend
- **Depends On** — plugin ini membutuhkan plugin tersebut untuk berjalan
- **Used By** — plugin lain yang mengkonsumsi data dari plugin ini
- **Domain** — batas domain bisnis

---

## Clinical Domain

### rawat_jalan
| Arah | Plugin |
|------|--------|
| Depends On | `pasien`, `master`, `dokter_ralan` |
| Used By | `kasir_rawat_jalan`, `laporan`, `vclaim`, `satu_sehat`, `laboratorium`, `radiologi` |

### rawat_inap
| Arah | Plugin |
|------|--------|
| Depends On | `pasien`, `master`, `dokter_ranap` |
| Used By | `kasir_rawat_inap`, `laporan`, `vclaim`, `satu_sehat`, `laboratorium`, `radiologi`, `apotek_ranap` |

### igd
| Arah | Plugin |
|------|--------|
| Depends On | `pasien`, `master`, `dokter_igd` |
| Used By | `kasir_rawat_jalan`, `laporan`, `vclaim` |

### operasi
| Arah | Plugin |
|------|--------|
| Depends On | `pasien`, `rawat_inap`, `master` |
| Used By | `laporan` |

---

## Pharmacy Domain

### farmasi
| Arah | Plugin |
|------|--------|
| Depends On | `master` (master_obat), `rawat_jalan`, `rawat_inap` |
| Used By | `apotek_ralan`, `apotek_ranap`, `inventaris`, `laporan` |

### apotek_ralan
| Arah | Plugin |
|------|--------|
| Depends On | `farmasi`, `rawat_jalan` |
| Used By | `kasir_rawat_jalan`, `laporan` |

### apotek_ranap
| Arah | Plugin |
|------|--------|
| Depends On | `farmasi`, `rawat_inap` |
| Used By | `kasir_rawat_inap`, `laporan` |

---

## Billing Domain

### kasir_rawat_jalan
| Arah | Plugin |
|------|--------|
| Depends On | `rawat_jalan`, `apotek_ralan`, `master` |
| Used By | `keuangan`, `laporan`, `vclaim` |

### kasir_rawat_inap
| Arah | Plugin |
|------|--------|
| Depends On | `rawat_inap`, `apotek_ranap`, `master` |
| Used By | `keuangan`, `laporan`, `vclaim` |

### keuangan
| Arah | Plugin |
|------|--------|
| Depends On | `kasir_rawat_jalan`, `kasir_rawat_inap` |
| Used By | `laporan` |

---

## BPJS Integration Domain

### vclaim
| Arah | Plugin |
|------|--------|
| Depends On | `pasien`, `rawat_jalan`, `rawat_inap`, `reg_periksa` |
| Used By | — (eksternal: BPJS API) |

### pcare
| Arah | Plugin |
|------|--------|
| Depends On | `pasien`, `master` |
| Used By | — (eksternal: BPJS PCare API) |

### bpjs_emr
| Arah | Plugin |
|------|--------|
| Depends On | `rawat_jalan`, `rawat_inap`, `vclaim` |
| Used By | — (eksternal: BPJS EMR API) |

---

## Diagnostics Domain

### laboratorium
| Arah | Plugin |
|------|--------|
| Depends On | `pasien`, `rawat_jalan`, `rawat_inap` |
| Used By | `laporan`, `satu_sehat` |

### radiologi
| Arah | Plugin |
|------|--------|
| Depends On | `pasien`, `rawat_jalan`, `rawat_inap` |
| Used By | `laporan`, `orthanc`, `mini_pacs` |

---

## Master Data Domain

### pasien
| Arah | Plugin |
|------|--------|
| Depends On | `master` |
| Used By | **semua modul klinis** (rawat_jalan, rawat_inap, igd, farmasi, vclaim, dll) |

### master
| Arah | Plugin |
|------|--------|
| Depends On | — (upstream, tidak bergantung ke modul lain) |
| Used By | **semua modul** |

---

## Reporting & Admin Domain

### laporan
| Arah | Plugin |
|------|--------|
| Depends On | semua modul (read-only query) |
| Used By | — |

### dashboard
| Arah | Plugin |
|------|--------|
| Depends On | semua modul (read-only aggregate) |
| Used By | — |

---

## Aturan Dependency

1. **Jangan circular dependency** — A bergantung ke B, B bergantung ke A → selalu refactor
2. **Cross-domain dependency** harus via shared tabel, bukan via direct plugin call
3. **BPJS domain** hanya boleh membaca data dari clinical/billing — tidak boleh menulis balik
4. **Reporting domain** hanya read-only — tidak boleh trigger perubahan data
5. Dependency baru lintas domain → wajib ADR sebelum implementasi
