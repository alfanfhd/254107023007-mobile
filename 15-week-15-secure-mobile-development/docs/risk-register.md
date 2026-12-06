# Risk Register – Campus Notify (Week 15)

Risiko sisa setelah hardening. Status: **Terbuka** (perlu tindakan), **Diterima** (disadari, dengan alasan).

| ID | Risiko sisa | Likelihood | Impact | Level | Keputusan | Alasan / tindak lanjut | Pemilik |
|----|-------------|-----------|--------|-------|-----------|------------------------|---------|
| SEC-004 | Login tiruan menerima kredensial apa pun | Tinggi (jika dirilis) | Tinggi | Tinggi | **Diterima** (hanya untuk tugas kuliah) | Tidak ada backend; tidak ada data nyata. Wajib diganti autentikasi server sebelum dirilis | Penyusun |
| SEC-007 | Rilis bertanda tangan debug key | Sedang | Tinggi | Tinggi | **Terbuka** | Hanya untuk distribusi internal. Sebelum Play Store: keystore rilis disimpan sebagai secret CI, bukan di repo | Penyusun |
| SEC-001-sisa | API key Gemini tetap ada di sisi klien (dimasukkan pengguna) | Sedang | Sedang | Sedang | **Diterima** | Pengguna memakai kunci miliknya sendiri; disimpan di Keystore. Solusi penuh: backend perantara | Penyusun |
| SEC-008 | Kunci API Firebase di repo tanpa pembatasan | Sedang | Sedang | Sedang | **Terbuka** | Batasi kunci di Google Cloud Console (package + SHA, API restriction) | Pemilik project Firebase |
| SEC-010 | 50 dependensi punya versi lebih baru | Sedang | Sedang | Sedang | **Terbuka** | Tinjau `flutter pub outdated`, upgrade bertahap dengan test; belum dikerjakan | Penyusun |
| SEC-009 | Tanpa certificate pinning | Rendah | Sedang | Rendah | **Diterima** | Hanya domain pihak ketiga yang dipanggil; pinning domain pihak ketiga berisiko memutus aplikasi saat sertifikat dirotasi | Penyusun |
| SEC-003-sisa | Obfuscation hanya menyulitkan, string literal tetap terbaca; belum otomatis di CI | Sedang | Rendah | Rendah | **Diterima** | Dibuktikan: literal `x-goog-api-key` masih ada di biner. Jangan taruh rahasia di kode | Penyusun |
| – | Perlindungan Keystore dan manifest belum diuji di perangkat nyata | Sedang | Sedang | Sedang | **Terbuka** | Tidak ada perangkat/emulator Android. Hanya diverifikasi lewat test, manifest hasil merge, dan analisis biner | Penyusun |
| – | Riwayat Git belum dipindai secret scanner | Rendah | Tinggi | Sedang | **Terbuka** | Jalankan alat scanning (mis. gitleaks) lalu rotasi bila ditemukan | Penyusun |
