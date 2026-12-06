# Week 15 – Secure Mobile Development

- **Nama**: Alfan Fahat Maulana · **NIM**: 254107023007
- **Aplikasi yang direview**: Campus Notify di [`11-week-11-performance-optimization`](../11-week-11-performance-optimization)
- **Ruang lingkup**: review keamanan kode klien (Flutter/Android). Tidak ada backend milik sendiri, tidak ada pengujian terhadap layanan pihak lain.

## Dokumen

| Dokumen | Isi |
|---------|-----|
| [docs/threat-model.md](docs/threat-model.md) | 11 aset, ancaman, kontrol awal, risiko awal (OWASP Mobile Top 10 2024) |
| [docs/security-review.md](docs/security-review.md) | 10 temuan, bukti sebelum/sesudah, mitigasi, status, catatan penggunaan AI |
| [docs/risk-register.md](docs/risk-register.md) | Risiko sisa dan keputusan menerima/menindaklanjuti |
| [docs/test-evidence.txt](docs/test-evidence.txt) | Keluaran test sebelum dan sesudah perbaikan |

## Ringkasan hasil

| ID | Temuan | Status |
|----|--------|--------|
| SEC-001 | API key Gemini di query string URL → dipindah ke header `x-goog-api-key` | Diperbaiki |
| SEC-002 | `allowBackup`/cleartext → `allowBackup=false`, `usesCleartextTraffic=false`, network security config | Diperbaiki |
| SEC-003 | Build rilis tanpa obfuscation → `--obfuscate --split-debug-info` (nama kelas hilang dari biner; literal tetap terbaca) | Diperbaiki |
| SEC-006 | `.gitignore` tanpa pola secret → `*.jks`, `key.properties`, `.env`, dll. | Diperbaiki |
| SEC-005 | Token di secure storage dan dihapus saat logout | Diverifikasi benar |
| SEC-004, 007, 008, 009, 010 | Login tiruan, debug signing, kunci Firebase, tanpa pinning, dependensi usang | Diterima / terbuka (lihat risk register) |

Perubahan kode dan test ada di proyek week 11: `lib/ai/ai_service.dart`, `android/app/src/main/AndroidManifest.xml`,
`android/app/src/main/res/xml/network_security_config.xml`, `.gitignore`, dan `test/security_test.dart` (7 test baru).
`flutter test`: **43 lulus** (sebelumnya 36). Test keamanan: 5 gagal sebelum perbaikan, semua lulus sesudahnya.

## Bukti visual: SEC-001 (API key di header)

Chrome DevTools pada aplikasi web, dengan key palsu: URL tanpa `?key=`, key ada di header `X-Goog-Api-Key`.

![SEC-001 request header](screenshots/sec-001-header.png)

## Keterbatasan (jujur)

- Tidak ada perangkat/emulator Android: demo `adb run-as` (codelab 4.6), uji secure storage di perangkat, dan uji pinning **tidak dilakukan**.
- Secret scanning riwayat Git dan MobSF **belum dijalankan**.
- Login masih tiruan; tidak ada pengujian otorisasi server karena tidak ada server.
- Satu-satunya screenshot adalah SEC-001 dari build web (key palsu), bukan dari perangkat Android. Bukti lain berupa keluaran test di `docs/test-evidence.txt`.
