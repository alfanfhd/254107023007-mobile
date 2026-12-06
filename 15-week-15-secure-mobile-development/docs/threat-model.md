# Threat Model – Campus Notify

Aplikasi: `11-week-11-performance-optimization` (Flutter, Android/web). Dibuat berdasarkan pembacaan kode, bukan pentest backend
(tidak ada backend milik sendiri: login memakai data tiruan, API kampus adalah `example-campus-api.test`).

## Empat pertanyaan

1. **Apa yang dilindungi?** Token sesi, API key Gemini milik pengguna, catatan pribadi (SQLite lokal), riwayat chat AI, token FCM, privasi pengguna di telemetry.
2. **Siapa yang bisa menyalahgunakan?** Orang yang memegang perangkat (hilang/dipinjam), penyadap jaringan publik, orang yang membongkar APK, penyerang yang membaca backup perangkat, dan siapa pun yang melihat repo publik.
3. **Lewat jalur apa?** Storage lokal, jaringan, log, backup, binary rilis, repo Git, dependensi.
4. **Kontrol apa yang ada?** Lihat tabel.

## Aset, ancaman, kontrol, risiko awal

| # | Aset | Ancaman | OWASP | Kontrol sebelum Week 15 | Risiko awal |
|---|------|---------|-------|--------------------------|-------------|
| A1 | API key Gemini | Bocor lewat URL (log proxy, riwayat, pesan error) | M1, M5 | Disimpan di `flutter_secure_storage`, **tetapi dikirim di query string** | **Tinggi** |
| A2 | Token akses/refresh | Terbaca dari storage biasa atau tersisa setelah logout | M9, M1 | `flutter_secure_storage` + `clear()` saat logout | Rendah |
| A3 | Data aplikasi di perangkat | Diekstrak lewat backup (`adb backup`/cloud backup) | M8, M9 | Tidak ada (`allowBackup` default true) | **Sedang** |
| A4 | Lalu lintas jaringan | Disadap/dimodifikasi lewat HTTP | M5 | Semua URL di kode HTTPS, tapi tidak dipaksa di level OS | **Sedang** |
| A5 | Logika & nama kelas di binary | Reverse engineering mudah | M7 | Tidak ada obfuscation | **Sedang** |
| A6 | Keystore, `.env`, secret | Ter-commit ke repo publik | M1, M2 | `.gitignore` tidak memuat pola secret | **Sedang** |
| A7 | Autentikasi/otorisasi | Login hanya validasi lokal (email ada `@`, password ≥ 6) | M3 | Tidak ada (data tiruan) | Tinggi bila dipakai produksi |
| A8 | Konfigurasi Firebase di repo | Penyalahgunaan API key Firebase | M1, M8 | Kunci memang publik, perlu pembatasan di Google Cloud | Sedang |
| A9 | Privasi telemetry | Data pribadi masuk Analytics/Crashlytics | M6 | Event hanya `screen_name` (Week 14) | Rendah |
| A10 | Dependensi | Paket usang/rentan | M2 | `pubspec.lock`; 50 paket punya versi lebih baru yang tidak kompatibel | Sedang |
| A11 | Sertifikat/TLS pihak ketiga | MITM pada panggilan ke Google | M5 | TLS bawaan sistem | Rendah |

Prioritas berdasarkan likelihood × impact: A1 dan A7 tertinggi, lalu A3/A4/A5/A6/A8/A10.
Hasil verifikasi dan perbaikan ada di [security-review.md](security-review.md); risiko sisa di [risk-register.md](risk-register.md).
