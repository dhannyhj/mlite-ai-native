# Coding Style - mLite Plugin PHP

## Struktur Plugin Nyata
- Controller utama umumnya ada di `Admin.php`.
- Metadata plugin ada di `Info.php`.
- Tampilan ada di folder `view/`.

## Konvensi Praktis
- Pertahankan pola nama method yang sudah ada per plugin.
- Letakkan business logic di controller/service layer plugin, bukan di view.
- Gunakan `$this->db` untuk query, bukan raw PDO.

## Error Handling
- Tangani kegagalan call eksternal dengan pesan operasional yang jelas.
- Pastikan jejak error bisa ditelusuri melalui log/respons API tersimpan.

## Komentar Kode
- Komentar singkat hanya untuk bagian yang rawan salah interpretasi domain.
- Hindari komentar verbose yang tidak menambah konteks klinis/operasional.
