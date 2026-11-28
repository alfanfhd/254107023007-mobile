# Week 13 – CI/CD dan Otomatisasi

Project yang diotomatisasi: [`12-week-12-testing-quality-assurance`](../12-week-12-testing-quality-assurance) (aplikasi Daftar Tugas + 22 test).
Workflow: [`.github/workflows/flutter-ci.yml`](../.github/workflows/flutter-ci.yml)

## Alur pipeline

commit / pull request → runner Ubuntu checkout source → setup Java 17 + Flutter stable →
`flutter pub get` → format → analyze → test (coverage) → build APK + AAB → upload artefak.

## Pemeriksaan yang dijalankan

| Step | Perintah | Gagal jika |
|------|----------|-----------|
| Format | `dart format --output=none --set-exit-if-changed lib test integration_test` | ada file belum terformat |
| Analisis | `flutter analyze --no-fatal-infos lib test integration_test` | ada error / warning |
| Test | `flutter test --coverage` | ada test gagal |
| Build | `flutter build apk --release` dan `flutter build appbundle --release` | build gagal |

Artefak: `android-builds` (APK + AAB) dan `coverage` (lcov.info), disimpan 7 hari.
Trigger: `push` dan `pull_request` ke `main` (hanya jika folder week 12 / workflow berubah), serta `workflow_dispatch`.
Permission: `contents: read`. `concurrency` membatalkan run lama pada ref yang sama.

## Masalah yang ditemukan dan diperbaiki saat menyiapkan pipeline

1. **Format**: 6 file di week 12 belum sesuai `dart format` → sudah diformat.
2. **Build Android**: Android Gradle Plugin `9.1.0` lebih rendah dari minimum Flutter (`9.1.1`) →
   dinaikkan di `android/settings.gradle.kts`. Tanpa pipeline, masalah ini baru ketahuan saat rilis.
3. **Analyze**: SDK stable 3.50 menandai `package:flutter/material.dart` sebagai *deprecated* (level info).
   Maka `--no-fatal-infos` dipakai agar info tidak menggagalkan build; error dan warning tetap menggagalkan.

## Bukti lokal (sebelum push)

- Format: bersih. Analyze: 0 error, 0 warning (4 info deprecated).
- `flutter test`: 22 test lulus.
- `flutter build apk --release` → `app-release.apk` (44.7 MB); `flutter build appbundle --release` → `app-release.aab` (44.9 MB).

Bukti run GitHub Actions (commit `272e657`): semua step hijau (format, analyze, test, build APK, build AAB, upload artefak `android-builds` dan `coverage`) → https://github.com/alfanfhd/254107023007-mobile/actions/runs/46161727196

## Versioning

`pubspec.yaml` dinaikkan dari `1.0.0+1` ke **`1.1.0+2`** (minor: pipeline CI + perbaikan build; build number +1).
Versi berikutnya: perbaikan bug → `1.1.1+3`; fitur baru → `1.2.0+3`. Tag rilis, mis. `v1.1.0`, dibuat pada commit yang sudah hijau.

## Risiko keamanan yang masih perlu ditangani

- Release build masih ditandatangani dengan **debug key** (`signingConfig = debug`) → tidak boleh dipublikasikan ke Play Store.
  Untuk rilis, simpan keystore sebagai GitHub Secret (base64) dan pakai hanya di workflow rilis terbatas (tag), bukan di PR.
- `applicationId` masih `com.example.testing_lab` (placeholder).
- Action memakai tag versi (`@v4`, `@v2`), bukan commit SHA → pertimbangkan pinning SHA.
- Tidak ada secret di repo/workflow; nilai `--dart-define` bukan rahasia karena bisa diekstrak dari aplikasi.
- Workflow belum mengunggah ke Play Store; persetujuan dan uji perangkat tetap manual.

## Refleksi

- **Ditemukan otomatis**: kode belum terformat dan versi AGP yang tidak kompatibel, sebelum masuk ke `main`.
- **Untuk menyelidiki build gagal**: log tiap step, commit/branch pemicu, versi Flutter/Java runner, dan artefak coverage.
- **Masih manual**: signing rilis, pengujian di perangkat nyata, review izin aplikasi, dan unggah ke Play Store.
