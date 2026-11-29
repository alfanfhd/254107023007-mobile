# Release Report — Campus Notify Beta (Week 14)

Aplikasi: Campus Notify (`11-week-11-performance-optimization`) · Package: `com.example.campus_notify`
Penyusun: Alfan Fahat Maulana (254107023007)

> **Aturan laporan ini:** hanya hal yang benar-benar dikerjakan yang ditulis sebagai fakta.
> Bagian bertanda **[BELUM DIISI]** menunggu bukti dari akun Firebase milik pemilik project
> (distribusi, dashboard, tester). Jangan diisi sebelum langkahnya benar-benar dijalankan.

## 1. Kandidat beta

| Item | Nilai |
|------|-------|
| Versi / build number | `1.1.0+2` (sebelumnya `1.0.0+1`) |
| Basis commit | `28b47d3` (+ perubahan Week 14, hash commit rilis **[BELUM DIISI]** setelah commit) |
| Artefak | `build/app/outputs/bundle/release/app-release.aab` (53,3 MB) |
| SHA-256 AAB | `db0f3570392c3d28469a7e39b2aca9b2fc57e909e61e05aff7a7cc81db5191e8` |
| Penandatanganan | Masih **debug key** → hanya untuk distribusi internal/Firebase App Distribution, **bukan** Play Store |

Pemeriksaan yang dijalankan lokal sebelum build:

| Pemeriksaan | Hasil |
|-------------|-------|
| `flutter pub get` | berhasil |
| `dart format --output=none --set-exit-if-changed lib test` | bersih |
| `flutter analyze --no-fatal-infos` | 0 error, 0 warning (hanya info `deprecated_member_use` dari SDK 3.50) |
| `flutter test` | 36 test lulus (30 lama + 6 baru untuk monitoring) |
| `flutter build appbundle --release` | berhasil |

Perubahan teknis untuk Week 14:

- Menambah `firebase_crashlytics ^5.4.1` dan `firebase_analytics ^12.6.1`.
- Plugin Gradle `com.google.firebase.crashlytics` (3.0.6) di `android/settings.gradle.kts` dan `android/app/build.gradle.kts`.
- AGP dinaikkan `9.1.0 → 9.1.1` (syarat minimum Flutter 3.50; tanpa ini build gagal).
- `MonitoringService` (`lib/core/monitoring/monitoring_service.dart`): memasang `FlutterError.onError` dan `PlatformDispatcher.instance.onError` setelah `Firebase.initializeApp()`.
- Halaman uji **Beta Monitoring** (ikon ♥ di AppBar Home) dengan dua tombol: event Analytics dan error non-fatal buatan.
- Kegagalan Firebase (mis. di desktop) ditelan, jadi aplikasi tidak crash karena monitoring.

## 2. Event Analytics

| Event | Parameter | Arti | Sensitif? |
|-------|-----------|------|-----------|
| `beta_feedback_sent` | `screen_name` (string, mis. `beta_monitoring`) | Tester menekan tombol uji pada layar tertentu | Tidak. Tidak ada email, token, ID pengguna, atau isi form |

Data yang **sengaja tidak dikirim** ke Analytics/Crashlytics/AI: email, password, token (access/refresh, FCM), isi catatan, isi chat AI, ID pengguna, URL privat.

## 2a. Keterbatasan akses dan jalur alternatif

Penyusun tidak memiliki perangkat Android dan laptop tidak cukup kuat untuk emulator Android Studio.
Sesuai catatan codelab ("jika akses layanan tidak tersedia, dokumentasikan demonstrasi alternatif beserta keterbatasannya"):

| Bagian tugas | Jalur yang dipakai | Keterbatasan |
|--------------|--------------------|--------------|
| Build kandidat | AAB release (`1.1.0+2`) berhasil dibuild lokal | Bertanda tangan debug |
| Distribusi ke tester | **[BELUM DIISI]** Firebase App Distribution ke teman ber-Android, atau tidak dilakukan | Tanpa perangkat Android, tidak ada bukti instalasi dan uji di perangkat |
| Analytics | Aplikasi web (`flutter run -d chrome`), app `campus_notify (web)` di project Firebase | Hanya mewakili platform web, bukan perilaku Android |
| Crashlytics | **Tidak diuji.** Crashlytics tidak mendukung web | Kode terpasang dan diuji unit; tidak ada bukti dashboard |

Build web release (`flutter build web --release`) berhasil dikompilasi. Kode memasang penangan Crashlytics hanya di luar web.
Unit test (`test/monitoring_test.dart`) membuktikan pemanggilan dan parameter yang benar, bukan bahwa data sampai ke dashboard.

## 3. Bukti distribusi

**[BELUM DIISI]** — isi setelah menjalankan langkah di bagian 7.

| Item | Nilai |
|------|-------|
| Jalur | Firebase App Distribution (tanpa Play Console) |
| Release/versi di console | _..._ |
| Tester diundang | _..._ (tulis inisial/jumlah, bukan email lengkap di repo publik) |
| Bukti | _screenshot halaman release + tester, email/data sensitif disamarkan_ |

## 4. Hasil uji di perangkat

**[BELUM DIISI]**

| Perangkat / OS | Build | Alur diuji | Hasil | Catatan |
|----------------|-------|------------|-------|---------|
| _..._ | 1.1.0+2 | login, feed pengumuman, catatan, AI chat, Beta Monitoring | _..._ | _..._ |

## 5. Verifikasi telemetry (dashboard)

Status akhir: **tidak terverifikasi di dashboard.**

| Pemeriksaan | Hasil |
|-------------|-------|
| Aplikasi web dijalankan (`flutter run -d chrome`), halaman Beta Monitoring dibuka, tombol event ditekan | Aplikasi menampilkan "Event beta_feedback_sent terkirim." ([screenshot](../screenshots/beta-monitoring-web.png)). Ini hanya berarti pemanggilan di kode tidak error |
| Event muncul di Firebase Analytics | **Tidak terbukti.** Realtime yang diperiksa adalah stream app Android (bukan web) dan menunjukkan 0 pengguna; stream web belum sempat diverifikasi ulang. Kemungkinan sebab lain: Brave Shields memblokir Analytics, atau Realtime web tertunda |
| Error non-fatal muncul di Crashlytics | **Tidak diuji.** Crashlytics tidak mendukung web dan tidak ada perangkat Android |
| Laporan bebas kredensial/data pribadi | Ya. Login memakai data tiruan, event hanya membawa `screen_name` |

![Beta Monitoring di Chrome setelah tombol event ditekan](../screenshots/beta-monitoring-web.png)

Yang dapat dipertanggungjawabkan: kode terpasang dan berjalan tanpa crash di web, serta test otomatis (`test/monitoring_test.dart`)
membuktikan pemanggilan dan parameter yang benar. Test itu **bukan** bukti bahwa data sampai ke dashboard.

Langkah lanjutan jika ingin melengkapi: pilih stream web di Analytics → Realtime, matikan Brave Shields, kirim event lagi;
untuk Crashlytics dan distribusi diperlukan perangkat Android (mis. teman sebagai tester App Distribution).

## 6. Temuan, dampak, dan keputusan

**[BELUM DIISI]** setelah pengujian beta. Template:

| # | Temuan | Versi/perangkat | Langkah reproduksi | Dampak | Keputusan (lanjut/tahan/rollback) | Penanggung jawab |
|---|--------|-----------------|--------------------|--------|-----------------------------------|------------------|
| 1 | _..._ | | | | | |

Kriteria keputusan: tahan perluasan distribusi jika ada crash pada alur utama (login, feed, catatan) atau
crash-free users turun jelas dibanding build sebelumnya; lanjutkan jika issue baru hanya minor dan sudah punya perbaikan terjadwal.

## 7. Langkah yang harus dijalankan pemilik akun Firebase

Project Firebase yang sudah terhubung: `campus-notify-651ff` (dari `firebase.json`).

1. Di Firebase Console, aktifkan **Crashlytics**, **Analytics**, dan **App Distribution** untuk app Android
   `com.example.campus_notify`.
2. Unggah AAB lewat console (App Distribution → Releases → upload), atau CLI:
   ```
   firebase appdistribution:distribute build/app/outputs/bundle/release/app-release.aab \
     --app 1:500871114974:android:d6c2b8a24c8d999968d24f \
     --testers "email-tester@contoh.com" \
     --release-notes "Beta 1.1.0+2: Crashlytics + Analytics"
   ```
   Untuk AAB, App Distribution mengharuskan app ditautkan ke Google Play; jika tidak bisa, bangun APK dengan
   `flutter build apk --release` dan unggah APK-nya.
3. Pasang di perangkat Android, login, buka **Beta Monitoring**, tekan kedua tombol.
4. Tunggu pemrosesan, periksa Analytics (DebugView) dan Crashlytics, lalu isi bagian 3–6 di atas.
5. Jika memakai Play Console Internal testing, jangan memakai debug key; siapkan keystore rilis sebagai secret, bukan di repo.

## 8. Penggunaan AI

| Item | Isi |
|------|-----|
| Alat | Claude Code (asisten pemrograman) |
| Dipakai untuk | Membaca instruksi codelab, merancang `MonitoringService`, halaman Beta Monitoring, test, konfigurasi Gradle, dan kerangka laporan ini |
| Konteks log yang dikirim ke AI | Hanya keluaran build/analyze/test lokal. Tidak ada log crash nyata, token, email, atau data pengguna (belum ada data produksi) |
| Cara memverifikasi saran AI | `flutter analyze`, `flutter test` (36 lulus), `flutter build appbundle --release` berhasil; konfigurasi Gradle dicek lewat build nyata; klaim dashboard **tidak** dibuat oleh AI |

Aturan saat memakai AI untuk log crash nanti: hapus token, email, ID pengguna, URL privat, dan payload sensitif; minta hipotesis
beserta bukti dan langkah reproduksi, lalu verifikasi dengan kode, test, dan perangkat sebelum percaya.

## 9. Risiko yang masih terbuka

- Rilis masih bertanda tangan debug dan `applicationId` `com.example.*` → belum layak Play Store.
- `google-services.json` dan `firebase_options.dart` ada di repo. Kunci API Firebase memang bukan rahasia, tetapi batasi (restrict) di Google Cloud Console.
- Crashlytics belum terverifikasi di dashboard sampai bagian 5 diisi.
- Plugin yang belum mendukung *Built-in Kotlin* menampilkan peringatan build; belum menggagalkan build.

## 10. Refleksi

1. **Bukti sebelum memperluas beta:** build kandidat lulus CI, minimal satu tester berhasil memasang dan menyelesaikan alur utama, telemetry terverifikasi di dashboard, dan tidak ada crash baru pada alur utama.
2. **Menahan atau melanjutkan:** lihat dampak ke alur utama dan jumlah pengguna terdampak; reproduksi bug dan cocokkan dengan stack trace, bukan hanya angka agregat.
3. **Data yang tidak perlu dikirim ke monitoring:** kredensial, token, email, isi catatan/chat, ID pengguna, dan payload mentah dari server.
