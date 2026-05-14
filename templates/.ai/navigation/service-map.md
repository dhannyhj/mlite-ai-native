# Service Map - External Integrations

## BPJS Ecosystem
| Plugin | Integrasi | Catatan Operasional |
|---|---|---|
| vclaim | BPJS VClaim | SEP harus valid sebelum klaim |
| pcare | BPJS PCare | fokus layanan FKTP |
| bpjs_emr | BPJS EMR | bridging data EMR |
| jkn_mobile | JKN Mobile | layanan mobile pasien |
| jkn_mobile_fktp | JKN Mobile FKTP | skenario FKTP |
| icare | iCare BPJS | verifikasi layanan tertentu |

## Kemenkes
| Plugin | Integrasi | Catatan Operasional |
|---|---|---|
| satu_sehat | SATUSEHAT API | validasi ICD-10/ICD-9-CM + consent |

## Komunikasi dan Pendukung
| Plugin | Fungsi |
|---|---|
| wagateway | notifikasi WhatsApp |
| vedika / veronisa | bridging service/antrian |
| orthanc / mini_pacs | penyimpanan dan akses imaging |

## Guardrail Integrasi
- Credential di settings, bukan hardcoded.
- Semua response API perlu disimpan untuk audit.
- Jika API down, proses harus fail-safe dan bisa dilacak.
