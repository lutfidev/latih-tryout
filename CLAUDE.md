# Latih Tryout (Flutter)

Aplikasi mobile simulasi CAT SKD CPNS untuk latihan. Awalnya untuk pemakaian pribadi, nanti dibuka
untuk umum. Bahasa produk dan komunikasi dengan pemilik repo: **bahasa Indonesia**.

Backend dan web ada di repo `latih-tryout-web` (Laravel REST API `/api/v1` + React SPA). Aplikasi ini
memakai API yang sama. Spesifikasi API: `docs/openapi.yaml` di repo web (juga di
`GET /api/v1/openapi.yaml`).

## Stack

| Bagian | Teknologi |
|---|---|
| Flutter | 3.50 stabil (Dart 3.14), Material dari paket `material_ui` |
| State | `flutter_bloc`: **Cubit** untuk state sederhana, **Bloc** untuk alur dengan banyak kejadian. Tidak memakai Riverpod. |
| Routing | `go_router` (redirect berdasarkan status masuk) |
| HTTP | `dio`, dibungkus `ApiClient` |
| Token | `flutter_secure_storage` (Keystore/Keychain) |
| Lainnya | `equatable`, `intl` (format WIB), `flutter_svg` (ikon dari design) |
| Test | `flutter_test`, `bloc_test`, `mocktail` |

Aturan arsitektur (sama dengan web):

- **Laravel adalah satu-satunya sumber data**: bank soal, sesi, timer, penilaian. Aplikasi tidak pernah
  menghitung nilai atau menentukan waktu habis sendiri.
- **Angka aturan SKD tidak pernah ditulis di kode** (jumlah soal, durasi, poin, ambang). Baca dari
  `GET /skd/rules` (`SkdRepository`) atau `rules` di objek sesi. Teks penilaian disusun di
  `lib/core/skd/skd_text.dart`. Test memakai aturan contoh dengan angka kecil (`test/helpers/fixtures.dart`).
- Bercabang berdasarkan `ApiException.code` (`not_enough_questions`, `session_finished`, ...), bukan
  teks `message`.
- Waktu dari server UTC; UI menampilkan WIB (`AppFormat`).
- Soal dibuat sendiri, tidak disalin dari sumber berbayar.

## Perintah

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1   # base URL wajib lewat dart-define
flutter analyze
flutter test
dart format lib test
flutter build apk --release --dart-define=API_BASE_URL=https://server/api/v1
flutter build web --release --no-web-resources-cdn --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

- Tanpa `API_BASE_URL`, aplikasi menampilkan layar "Alamat server belum diatur". Jangan menulis URL di kode.
- Backend lokal: di repo web jalankan `php artisan migrate:fresh --seed` lalu
  `php artisan serve --host=0.0.0.0`. Akun contoh: `peserta@example.test` / `password`.
  Dari HP di jaringan yang sama pakai IP laptop, bukan `127.0.0.1`.
- Android mengizinkan HTTP (`usesCleartextTraffic`) supaya bisa ke server lokal. Ganti ke HTTPS saja
  sebelum rilis umum.
- `/komponen` (katalog komponen) hanya ada di build debug.

## CI (`.github/workflows/ci.yml`)

1. `analyze-test`: `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test`.
2. `build-apk`: `flutter build apk --release`, diunggah sebagai artifact `latih-tryout-apk-<run>`
   (simpan 14 hari). `API_BASE_URL` diambil dari input `workflow_dispatch` atau variabel repo
   `API_BASE_URL` (Settings → Secrets and variables → Actions → Variables).
   APK ditandatangani kunci debug runner: memasang build baru di atas build lama bisa ditolak Android,
   jadi hapus aplikasi lama dulu sampai ada keystore rilis.

## Struktur

```
lib/
  main.dart                       baca API_BASE_URL, siapkan ApiClient + repository, runApp
  app.dart                        MaterialApp.router, RepositoryProvider, AuthBloc
  routing/router.dart             rute + authRedirect (publik / butuh login / /memuat)
  core/
    config/app_config.dart        API_BASE_URL dari --dart-define
    api/api_client.dart           Dio + header Bearer + ApiException; onUnauthenticated (401)
    api/api_exception.dart        {message, code, details, errors}
    storage/token_storage.dart    SecureTokenStorage, MemoryTokenStorage (test)
    theme/tokens.dart             AppColors, AppRadius, AppSpace, AppShadows, AppBreakpoints, AppSizes
    theme/app_text.dart           tipografi (Inter)
    theme/app_theme.dart          ThemeData polos (tanpa ripple, typography tanpa line-height M3)
    format/format.dart            tanggal & jam WIB, inisial
    skd/skd_text.dart             rentang nomor soal & kalimat penilaian dari SkdRules
  data/
    models/                       model per skema openapi.yaml (fromJson manual, Equatable)
    repositories/                 AuthRepository, SkdRepository, ExamSessionRepository
  features/
    auth/                         AuthBloc, LoginCubit/RegisterCubit, layar Masuk/Daftar, AuthGate (/memuat)
    skd/skd_rules_cubit.dart      aturan untuk Landing
    landing/                      layar Landing
    persiapan/                    PersiapanBloc + layar Persiapan
    ujian/                        sementara: penanda setelah "Mulai Ujian" (layar Ujian fase berikutnya)
    komponen/                     katalog komponen (debug)
  widgets/                        komponen dasar dari artboard Komponen (lihat di bawah)
  widgets/layout/                 SiteHeader/SiteFooter, ExamHeader/ExamFooter, responsive, EqualGrid
test/
  helpers/                        fixtures (aturan contoh), mocks, pumpScreen
  core/ data/ routing/ widgets/ features/
assets/fonts/                     Inter 4.1 statis (400/500/600/700) + lisensi OFL
```

Rute: `/` Landing, `/masuk?next=`, `/daftar?next=`, `/memuat` (cek token), `/persiapan`,
`/ujian/:id` (sementara), `/komponen` (debug).

## Design

Sumber: Claude Design https://claude.ai/code/artifact/c0c1ed3d-31ae-47a4-98c9-c417814dc588.
Artboard mobile 390 (Landing, Persiapan, Ujian, Daftar Soal, Selesai, Waktu Habis, Hasil) dan
Ujian tablet 834. Untuk Landing/Persiapan di 834 belum ada artboard: ikuti versi web di lebar 834
(breakpoint `md` = 768). Masuk/Daftar tidak ada di design: memakai header Landing + kartu standar,
sama dengan web.

### Token (`lib/core/theme/tokens.dart`)

Nilainya sama dengan `@theme` di `resources/css/app.css` repo web. Pakai nama token, bukan hex.

| Token | Hex | Pemakaian |
|---|---|---|
| `primary` / `primaryHover` / `primaryPressed` | `#1E4E9C` / `#173E7D` / `#12336A` | tombol utama, soal aktif |
| `header` | `#12366E` | header ujian, kotak CTA |
| `headerLine` / `headerInk2` | `#7F9CCB` / `#D5E0F2` | tag SIMULASI & teks sekunder di atas `header` |
| `danger` | `#C62828` | Selesai Ujian, timer < `warning_seconds`, bar di bawah ambang |
| `selected` / `selectedInk` | `#EAF1FB` / `#12336A` | pilihan terpilih, badge subtes |
| `hoverSurface` / `focusRing` | `#F7F9FC` / `#93B4E8` | hover, ring fokus & soal aktif |
| `canvas` / `surface` | `#F3F5F8` / `#FFFFFF` | latar halaman / kartu |
| `line` / `lineSoft` / `lineStrong` | `#D8DEE8` / `#EEF1F5` / `#C9CED6` | border, pemisah baris, pegangan lembar |
| `ink` / `ink2` | `#1F2937` / `#5B6577` | teks utama / sekunder |
| `optionRing` | `#8C96A8` | lingkaran huruf pilihan, kotak centang |
| `qEmpty` / `qAnswered` / `qDoubtful` | `#E5E7EB` / `#15803D` / `#F5B800` | status nomor soal |
| `success*` / `danger*` | lihat file | badge Benar/Salah, status Memenuhi |

Aturan visual:

- Font **Inter** di-bundle (`assets/fonts`), grid 8px. Line-height `null` (= "normal" seperti design);
  paragraf memakai `AppText.paragraph` (1.6). Theme memakai typography polos karena Material 3
  menambahkan line-height 1.43 dan letter-spacing ke semua teks.
- Radius 6px (tombol, nomor soal), 8px (kartu, pilihan), 4px (badge). Bayangan hanya modal.
- Tombol 44px (layar mobile 52px untuk aksi utama), padding 20px, 15/600. Tidak ada ripple.
- Nomor soal 38px / 44px mobile; ragu-ragu = segitiga gelap kiri atas, dijawab + ragu = titik hijau.
  Status tidak hanya lewat warna (label semantik).
- Pilihan jawaban min 52px, lingkaran 30px, semantik radio.

### Widget (`lib/widgets`)

`AppButton` (primary/secondary/danger/inverse, md/lg, loading), `DoubtfulButton`, `AppTextLink`,
`AppCard` + `AppCardHeader` + `SectionLabel`, `AppBadge` + `SimulationTag`, `AppAlert` + `StatusBanner`,
`AppTextField`, `AppCheckbox`, `QuestionNumberTile`, `AnswerOption`, `TimerPill`, `ScoreBar`,
`AppModal`/`showAppModal`, `showAppSheet`, `AppIconView` (ikon SVG dari design), `LoadingView`/`ErrorView`.
Semua digambar sendiri di atas `Pressable` (hover/pressed/fokus/keyboard), tanpa library UI.

## Konvensi kode

- `dart format` (lebar 80, default) dan `flutter analyze` bersih. Lint tambahan di `analysis_options.yaml`.
- Panggil API hanya lewat repository di `lib/data/repositories`. Layar tidak memakai Dio langsung.
- Model baru mengikuti skema `openapi.yaml` (nama field camelCase, `fromJson` manual) dan diberi test
  parsing di `test/data/models_test.dart`.
- Setiap Bloc/Cubit punya `bloc_test`. Layar diuji dengan `pumpScreen` + repository tiruan.
- Teks UI bahasa Indonesia sesuai copy di design.
- Commit atas nama `lutfidev`, tanpa trailer atau atribusi Claude.

## Alur kerja

Per fase, berurutan, satu PR per fase. Di akhir fase perbarui bagian **Status** di bawah.

## Status

**Fase 5 (fondasi Flutter):** selesai di PR pertama repo ini.

- Fondasi: theme dari token, Inter, klien API + token Sanctum (`/auth/token`) di secure storage,
  model semua skema openapi, repository untuk semua endpoint `/exam-sessions` (ujian, hasil, review
  sudah siap untuk fase berikutnya).
- Layar: Landing, Masuk, Daftar, Persiapan (data dari `/auth/me`, `/skd/rules`, `/exam-sessions`).
  "Mulai Ujian" memanggil `POST /exam-sessions` lalu membuka `/ujian/:id` sementara.
- Keputusan: Login memakai token (bukan cookie), jadi tidak ada "Ingat saya". 401 dari request bertoken
  mengeluarkan peserta (`AuthSessionExpired`). Bila server tidak terjangkau saat membuka aplikasi,
  token disimpan dan layar `/memuat` menawarkan "Coba lagi".

Perbedaan dengan design yang masih tersisa:

- Persiapan: tautan "Ubah data" di kartu Data Peserta belum ada (belum ada endpoint ubah profil, web
  juga belum). Tanggal lahir tampil "—" karena pendaftaran belum mengisi `birth_date`.
- Persiapan: tautan "Riwayat" di header (ada di web) belum ada karena layar Riwayat belum dibuat.
- Landing: centang "Gratis, tanpa daftar akun" diganti "Gratis, cukup daftar dengan email" (mengikuti web,
  karena simulasi butuh akun).
- Tata tertib poin 5 memakai "menutup aplikasi" (bukan "halaman").
- Huruf tebal sedikit lebih tipis dan baris teks bisa patah di tempat berbeda dibanding browser karena
  perbedaan render teks Flutter; ukuran dan jarak sama dengan artboard.
- Layar Ujian, Selesai/Waktu Habis, Hasil & Pembahasan, Riwayat: fase berikutnya.
