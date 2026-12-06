# Security Review – Campus Notify (Week 15)

Ruang lingkup: kode aplikasi `11-week-11-performance-optimization` pada commit dasar `aeef6a7`.
Metode: inventaris → review statis (`grep` rahasia, baca kode, manifest) → test → perbaikan → uji ulang.
Tidak ada uji terhadap layanan pihak lain. Tidak ada token/kredensial/data pribadi dalam dokumen ini.

Pemeriksaan awal yang dijalankan:

```
grep -RIn --exclude-dir=build --exclude-dir=.dart_tool -iE "(api[_-]?key|secret|password|token)" lib
```
Hasil: tidak ada kunci/secret yang di-hardcode di `lib/` (kecuali `lib/firebase_options.dart`, lihat SEC-008). Semua kecocokan lain adalah nama variabel atau kode
penyimpanan di `flutter_secure_storage` (false positive setelah dibaca manual).

## Ringkasan

| ID | Temuan | OWASP | Severity | Status |
|----|--------|-------|----------|--------|
| SEC-001 | API key Gemini dikirim di query string URL | M1, M5 | **Tinggi** | **Diperbaiki** |
| SEC-002 | `allowBackup` aktif dan cleartext tidak dilarang di manifest | M8, M5 | Sedang | **Diperbaiki** |
| SEC-003 | Build rilis tanpa obfuscation | M7 | Sedang | **Diperbaiki** (prosedur build) |
| SEC-004 | Login tiruan: password apa pun ≥ 6 karakter diterima | M3 | Tinggi (jika produksi) | Diterima (lihat register) |
| SEC-005 | Siklus hidup token (simpan/hapus saat logout) | M9, M1 | – | Diverifikasi benar, test ditambah |
| SEC-006 | `.gitignore` tidak mengecualikan keystore/secret | M1, M2 | Sedang | **Diperbaiki** |
| SEC-007 | Rilis ditandatangani dengan debug key | M7, M8 | Tinggi untuk Play Store | Terbuka |
| SEC-008 | Konfigurasi Firebase ada di repo | M1, M8 | Rendah–Sedang | Terbuka (butuh aksi di Google Cloud) |
| SEC-009 | Tidak ada certificate pinning | M5 | Rendah | Diterima |
| SEC-010 | Dependensi usang (50 paket punya versi lebih baru) | M2 | Sedang | Terbuka |

## Perbaikan nyata (bukti sebelum dan sesudah)

Test keamanan: [`test/security_test.dart`](../../11-week-11-performance-optimization/test/security_test.dart) (7 test baru).

### SEC-001 – API key di URL (diperbaiki)

- **Bukti:** `lib/ai/ai_service.dart` memanggil `Uri.parse('$_defaultUrl?key=$apiKey')`. Kunci ikut tercatat di log proxy/server, riwayat, dan bisa muncul di pesan error.
- **Dampak:** kunci Gemini milik pengguna bocor → penyalahgunaan kuota/tagihan. **Kemungkinan:** sedang. **Severity:** tinggi.
- **Perbaikan:** URL tanpa query, kunci dikirim lewat header `x-goog-api-key`.
- **Sebelum:** test `SEC-001 ... key dikirim lewat header, bukan query string` **gagal**.
- **Sesudah:** test lulus; test lama `ai_service_test.dart` yang justru mewajibkan `?key=` diperbarui agar memeriksa header.
- **Bukti di browser (Chrome DevTools, aplikasi web, key palsu `KEY-PALSU-123`):** request POST ke `generativelanguage.googleapis.com` menampilkan
  `:path /v1beta/models/gemini-1.5-flash:generateContent` **tanpa** `?key=`, dan header `X-Goog-Api-Key: KEY-PALSU-123`. Respons 400 (key palsu ditolak Google) menunjukkan kunci dikenali lewat header.

  ![Request header SEC-001](../screenshots/sec-001-header.png)

  Keterbatasan bukti: ini dari build web (debug), bukan dari perangkat Android. Kunci yang dipakai palsu; kunci asli tidak dimasukkan ke screenshot.
- **Catatan:** kunci tetap ada di sisi klien dan bisa disadap di perangkat pengguna sendiri. Solusi penuh adalah backend perantara (tidak ada di proyek ini).

### SEC-002 – Hardening manifest (diperbaiki)

- **Bukti:** `AndroidManifest.xml` tidak memuat `allowBackup`, `usesCleartextTraffic`, maupun `networkSecurityConfig`. Default `allowBackup=true` memungkinkan data aplikasi masuk ke backup.
- **Perbaikan:** `android:allowBackup="false"`, `android:usesCleartextTraffic="false"`, dan `res/xml/network_security_config.xml` (`cleartextTrafficPermitted="false"`, hanya trust anchor sistem).
- **Sebelum:** 3 test manifest **gagal**.
- **Sesudah:** 3 test lulus. Diverifikasi juga pada manifest hasil merge build rilis (`build/app/intermediates/merged_manifest/release/.../AndroidManifest.xml`): ketiga atribut ada, dan tidak ada `android:debuggable`.
- **Risiko baru yang dipertimbangkan:** aplikasi tidak bisa memanggil HTTP biasa. Semua endpoint di kode sudah HTTPS, jadi tidak ada fitur yang rusak.

### SEC-003 – Obfuscation build rilis (diperbaiki lewat prosedur build)

- **Bukti:** tanpa `--obfuscate`, nama kelas Dart terbaca di biner.
- **Perbaikan:** build rilis memakai
  ```
  flutter build apk --release --obfuscate --split-debug-info=build/symbols
  flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
  ```
  Folder simbol disimpan di luar repo (di-ignore) untuk membaca stack trace.
- **Sesudah (dicek di `libapp.so` arm64 dari APK rilis):** string `MonitoringService`, `AiService`, `TokenStore` **tidak ditemukan** lagi. String literal `x-goog-api-key` **masih ada**.
  Jadi obfuscation menyulitkan pembacaan nama, tetapi **bukan enkripsi** dan tidak menyembunyikan literal.
- **Keterbatasan:** ini perubahan prosedur build, belum otomatis di CI (CI week 12 tidak membangun proyek ini).

### SEC-006 – Higiene secrets repo (diperbaiki)

- **Perbaikan:** `.gitignore` memuat `*.jks`, `*.keystore`, `key.properties`, `.env`, `.env.*`, dan `/build/symbols/`.
- **Sebelum:** test `SEC-006` **gagal**. **Sesudah:** lulus.
- **Catatan:** pola ini hanya mencegah commit ke depan. Riwayat Git lama tidak diperiksa dengan alat secret scanning khusus; jika ada secret lama, anggap bocor dan rotasi.

## Diverifikasi tanpa perubahan

### SEC-005 – Siklus hidup token

`TokenStore` memakai `flutter_secure_storage`; logout memanggil `clear()` (`deleteAll`). Dua test baru (simpan/baca dan hapus saat logout) **lulus sejak awal**, jadi
tidak ada celah di bagian ini. Unit test tidak membuktikan perlindungan Keystore di perangkat; itu belum diuji di perangkat Android (tidak tersedia).

## Temuan yang tidak diperbaiki

- **SEC-004:** `AuthRepositoryImpl` hanya memeriksa `email.contains('@')` dan `password.length >= 6`, lalu membuat token palsu. Ini sengaja (tidak ada backend); jangan dipakai produksi.
- **SEC-007:** rilis masih memakai `signingConfig = debug`.
- **SEC-008:** `google-services.json` dan `firebase_options.dart` ter-commit. Kunci API Firebase memang bukan rahasia, tetapi sebaiknya dibatasi (package name/SHA, API restriction) di Google Cloud Console.
- **SEC-009:** tanpa pinning. Aplikasi hanya memanggil layanan pihak ketiga (Google, picsum.photos); codelab menyarankan tidak mem-pin domain pihak ketiga.
- **SEC-010:** `flutter pub get` melaporkan 50 paket dengan versi lebih baru yang tidak kompatibel dengan constraint; belum ditinjau satu per satu.

## Uji yang tidak dilakukan

- Pengamatan `adb shell run-as ... shared_prefs` (demo codelab 4.6) **tidak dilakukan**: tidak ada perangkat/emulator Android.
- Uji secure storage dan pinning di perangkat: tidak dilakukan. Bukti SEC-001 hanya dari build web.
- MobSF dan secret scanning riwayat Git: tidak dijalankan.

## Penggunaan AI

| Item | Isi |
|------|-----|
| Alat | Claude Code |
| Dipakai untuk | Review awal kode (grep rahasia, baca manifest/`ai_service`/`TokenStore`), usulan temuan, penulisan test dan perbaikan, kerangka dokumen |
| Konteks yang dibagikan ke AI | Kode sumber aplikasi dan keluaran build/test lokal. Tidak ada token, kunci asli, data pribadi, atau log produksi |
| Usulan AI yang ditolak/dibatasi | **Certificate pinning**: tidak diterapkan karena hanya ada domain pihak ketiga. **Obfuscation sebagai pengaman utama**: ditolak, hanya dianggap penghalang tambahan (terbukti literal tetap terbaca) |
| Verifikasi | Test gagal-dulu lalu lulus (SEC-001/002/006), pengecekan manifest hasil merge, pengecekan string di `libapp.so`, `flutter analyze`, `flutter test` (43 lulus) |

Checklist verifikasi AI: temuan merujuk kode versi saat ini (ya, dibaca langsung); false positive (hasil grep disaring manual); false negative
(mungkin ada: belum ada pentest/MobSF); rekomendasi sesuai versi paket (`FlutterSecureStorage.setMockInitialValues` dicek ada di v11.2.0); risiko baru perbaikan (cleartext dilarang, endpoint sudah HTTPS).
