# Latih Tryout (Flutter)

Aplikasi mobile simulasi CAT SKD CPNS untuk latihan. Memakai REST API `/api/v1` dari repo
[latih-tryout-web](https://github.com/lutfidev/latih-tryout-web).

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=http://<ip-laptop>:8000/api/v1
flutter analyze && flutter test
```

APK hasil CI bisa diunduh dari tab **Actions** → run terbaru → artifact `latih-tryout-apk-*`.
Atur alamat server lewat variabel repo `API_BASE_URL` atau input saat menjalankan workflow secara manual.

Panduan lengkap (struktur, design tokens, konvensi): [CLAUDE.md](CLAUDE.md).

Simulasi, tidak berafiliasi dengan instansi pemerintah.
