# SIBD RSUD-POLMAN

Sistem Informasi Bank Darah (SIBD) RSUD Polewali Mandar — aplikasi web untuk
mengelola stok darah, data pendonor, permintaan darah, dan informasi Bank Darah
dalam satu tempat.

Antarmuka berbahasa Indonesia, dirancang desktop-first, dan tetap nyaman
digunakan pada layar yang lebih kecil.

## Fitur

- **Login & registrasi** — akses sistem hanya setelah masuk. Akun baru dapat
  didaftarkan langsung dari halaman login dan otomatis masuk setelah berhasil.
- **Dashboard** — ringkasan stok, pendonor siap donor, permintaan aktif,
  carousel informasi layanan, serta pengumuman terbaru.
- **Stok darah** — ringkasan per golongan dan komponen (PRC, WB, TC, FFP),
  filter status, detail stok, dan pembaruan stok (tambah/kurangi).
- **Pendonor** — pencarian, filter kelayakan dan golongan darah, pendaftaran
  pendonor baru, serta detail riwayat donor.
- **Permintaan darah** — pengajuan permintaan baru, filter status, pemrosesan,
  penolakan, dan penandaan terpenuhi dengan pengurangan stok otomatis.
- **Pencarian global** — pencarian langsung lintas stok, pendonor, permintaan,
  dan informasi, lengkap dengan sorotan kata kunci dan filter kategori.
- **Navigasi ganda** — menu utama di header dan *bottom navigation bar* yang
  tetap terlihat di bawah layar, sehingga perpindahan halaman tetap cepat di
  layar lebar maupun sempit.
- **Akun & sesi** — akun dan sesi disimpan di `localStorage` melalui
  `shared_preferences`; kata sandi di-hash dengan SHA-256.

## Akun demo

| Email                        | Kata sandi   | Peran         |
| ---------------------------- | ------------ | ------------- |
| `admin@rsudpolman.go.id`     | `admin123`   | Administrator |
| `petugas@rsudpolman.go.id`   | `petugas123` | Petugas       |

Halaman login juga menyediakan tombol isi otomatis akun demo.

## Menjalankan

Prasyarat: Flutter 3.50+ (Dart 3.14+) dengan dukungan web.

```bash
flutter pub get
flutter run -d chrome
```

Alternatif tanpa membuka Chrome otomatis:

```bash
flutter run -d web-server --web-port 8080
```

## Build produksi

```bash
flutter build web
```

Hasil build berada di `build/web`. Jalankan dengan web server statis, contoh:

```bash
python -m http.server 8080 --directory build/web
```

Lalu buka `http://localhost:8080`.

## Pemeriksaan

```bash
flutter analyze
flutter test
```

## Struktur proyek

```text
lib/
  core/
    auth_service.dart   # akun, sesi, hash kata sandi
    data_store.dart     # model & data demo, pencarian, mutasi
    formatters.dart     # format tanggal, angka, sapaan
    navigation.dart     # enum halaman
    theme.dart          # palet warna & tema
    validators.dart     # validasi form
  pages/
    app_shell.dart      # kerangka aplikasi, navigasi, drawer
    dashboard_page.dart
    stock_page.dart
    donors_page.dart
    requests_page.dart
    search_page.dart
    login_page.dart
    register_page.dart
  widgets/
    common.dart         # komponen UI bersama
    navbar.dart
    hero_carousel.dart
    info_dialog.dart
    footer.dart
  main.dart             # bootstrap aplikasi & AuthGate
```

## Catatan

- Data stok, pendonor, permintaan, dan informasi merupakan **data demo
  in-memory**; perubahan akan kembali ke data awal saat halaman dimuat ulang.
- Akun yang didaftarkan tetap tersimpan di penyimpanan lokal browser.
- Penyimpanan kata sandi SHA-256 tanpa salt ini hanya untuk keperluan demo,
  bukan untuk produksi.
