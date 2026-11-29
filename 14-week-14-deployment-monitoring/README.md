# Week 14 – Deployment dan Monitoring

- **Nama**: Alfan Fahat Maulana · **NIM**: 254107023007
- **Aplikasi**: Campus Notify di [`11-week-11-performance-optimization`](../11-week-11-performance-optimization) (versi `1.1.0+2`)
- **Firebase project**: `campus-notify-651ff`
- **Laporan rilis**: [`docs/release-report.md`](docs/release-report.md)

## Yang dikerjakan

| Tugas codelab | Status | Lokasi |
|---------------|--------|--------|
| Kandidat beta: versi, build number, AAB, hasil pemeriksaan | Selesai | `release-report.md` bagian 1 |
| Crashlytics + satu event Analytics non-sensitif (kode) | Selesai | `lib/core/monitoring/monitoring_service.dart`, halaman `beta_monitoring_page.dart` |
| Test otomatis monitoring | Selesai (36 test lulus) | `test/monitoring_test.dart` |
| Distribusi beta dan uji di perangkat | Belum, tidak ada perangkat Android | `release-report.md` bagian 2a, 3, 4 |
| Verifikasi dashboard Crashlytics/Analytics | Tidak terverifikasi (event terkirim dari aplikasi web, belum terlihat di dashboard; Crashlytics tidak didukung web) | `release-report.md` bagian 5 |
| `docs/release-report.md` | Selesai (bagian bukti menunggu) | folder `docs/` |
| Catatan penggunaan AI | Selesai | `release-report.md` bagian 8 |

Keterbatasan akses dan jalur alternatif dijelaskan di laporan. Tidak ada bukti dashboard atau distribusi yang dibuat-buat.

## Kode yang ditambahkan (di proyek week 11)

- `lib/core/monitoring/monitoring_service.dart` – handler error global dan pembungkus Analytics/Crashlytics.
- `lib/features/beta_monitoring/presentation/pages/beta_monitoring_page.dart` – halaman uji (ikon ♥ di Home).
- `test/monitoring_test.dart` – 6 test.
- Gradle: plugin `com.google.firebase.crashlytics`, AGP `9.1.1`.

## Screenshots

- [`screenshots/beta-monitoring-web.png`](screenshots/beta-monitoring-web.png) – halaman Beta Monitoring di Chrome setelah tombol event ditekan (sisi aplikasi saja).
