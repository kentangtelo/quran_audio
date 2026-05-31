


# 📖 Al-Quran Music

> **Al-Quran Audio Player** — Aplikasi Flutter buat dengerin murottal Al-Quran dari qari ternama seluruh dunia.

---

## 🎥 Demo

https://github.com/user-attachments/assets/4eded901-b23e-4a7a-9b86-ecb1cd84678c

> Klik play buat liat demo aplikasi.

---

## 📱 Screenshot

<p align="center">
  <img src="visual1.png" alt="Home Screen" width="200"/>
  <img src="visual2.png" alt="Search Screen" width="200"/>
  <img src="visual3.png" alt="Surahs Screen" width="200"/>
  <img src="visual4.png" alt="Surah Detail" width="200"/>
</p>

---

## ✨ Fitur

- **🎧 Audio Player Lengkap** — Streaming murottal per-ayat dengan play/pause, skip, seek, dan progress tracking
- **🌊 Animasi Waveform** — Animasi gelombang sinus warna emerald-to-gold yang berdenyut pas lagi main
- **🔍 Pencarian Cerdas** — Cari surah & qari dengan algoritma skoring (exact match, prefix, substring, tulisan Arab)
- **📖 Detail Surah** — Lihat semua 114 surah dan mainin ayat tertentu dengan sekali tap
- **🎙️ 20 Qari** — Daftar qari ternama: Mishary Alafasy, Abdul Basit, Sudais, dan lainnya
- **🌙 Dark Mode** — Tema terang & gelap ngikutin pengaturan sistem
- **🎨 Tema Emerald & Gold** — Palet warna elegan khas Quran
- **🔊 Background Audio** — Playback tetep jalan di background dengan kontrol notifikasi & lock screen
- **⚡ Bloc State Management** — State management yang predictable pake `flutter_bloc` (Cubit)

---

## 🛠 Tech Stack

| Kategori             | Teknologi                                                                                                    |
| -------------------- | ------------------------------------------------------------------------------------------------------------ |
| **Framework**        | [Flutter](https://flutter.dev) 3.9+                                                                          |
| **Bahasa**           | [Dart](https://dart.dev) 3.9+                                                                                |
| **State Management** | [flutter_bloc](https://pub.dev/packages/flutter_bloc) 9.1+ (Cubit)                                           |
| **Audio Player**     | [just_audio](https://pub.dev/packages/just_audio) 0.9+                                                       |
| **Background Audio** | [audio_service](https://pub.dev/packages/audio_service) 0.18+                                                |
| **HTTP Client**      | [http](https://pub.dev/packages/http) 1.2+                                                                   |
| **Reactive Streams** | [rxdart](https://pub.dev/packages/rxdart) 0.28+                                                              |
| **Local Storage**    | [shared_preferences](https://pub.dev/packages/shared_preferences) 2.3+                                       |
| **Permissions**      | [permission_handler](https://pub.dev/packages/permission_handler) 12.0+                                      |
| **Testing**          | flutter_test, [mocktail](https://pub.dev/packages/mocktail), [bloc_test](https://pub.dev/packages/bloc_test) |

---

## 🏗 Arsitektur

Proyek ini pake arsitektur **feature-first, clean-layered**:

```
┌─────────────────────────────────────────┐
│               App Layer                  │
│  bootstrap → router → shell → nav       │
├─────────────────────────────────────────┤
│            Features Layer                │
│  home/     search/     surahs/           │
│  player/   shared/                       │
│  (masing-masing ada bloc/ + screen)      │
├─────────────────────────────────────────┤
│              Core Layer                  │
│  audio handler, DI, theme                │
├─────────────────────────────────────────┤
│              Data Layer                  │
│  API client, models (surah/ayah/reciter) │
└─────────────────────────────────────────┘
```

### Tanggung Jawab Tiap Layer

| Layer        | Fungsi                                                                                                                                 |
| ------------ | -------------------------------------------------------------------------------------------------------------------------------------- |
| **App**      | Bootstrap aplikasi (`AppBootstrap`), routing (`AppRouter`), shell + bottom nav (`AppShell`, `AppBottomNav`)                            |
| **Features** | UI & business logic per fitur. Tiap fitur punya `bloc/` (Cubit + State) dan screen/widget sendiri                                      |
| **Core**     | Komponen lintas fitur: `AudioPlayerHandler` (integrasi audio_service), `AppDependencies` (DI container), `AppTheme`/`AppColors` (tema) |
| **Data**     | API client (`QuranApiClient`) dan data models (`SurahModel`, `AyahModel`, `ReciterEditionModel`)                                       |

### State Management

Semua state dikelola pake **Cubit** (versi ringan dari Bloc):

- `PlayerCubit` — Ngatur state playback audio, queue, dan kontrol
- `SurahsCubit` — Load dan sediain daftar 114 surah
- `RecitersCubit` — Load dan sediain daftar 20 qari pilihan

---

## 📁 Struktur Proyek

```
quran_music/
├── assets/
│   ├── audio/                          # File audio
│   └── images/                         # Icon & gambar
├── lib/
│   ├── main.dart                       # Entry point
│   ├── serapp/
│   │   └── app_assets.dart             # Konstanta asset (auto-generated)
│   └── src/
│       ├── app/
│       │   ├── app.dart                # MaterialApp + tema
│       │   ├── app_assets.dart         # Path asset
│       │   ├── app_bootstrap.dart      # Init + setup audio_service
│       │   ├── app_bottom_nav.dart     # Bottom nav 3 tab
│       │   ├── app_router.dart         # Route generation
│       │   ├── app_routes.dart         # Konstanta nama route
│       │   └── app_shell.dart          # Shell dgn IndexedStack + BlocProviders
│       ├── core/
│       │   ├── audio/
│       │   │   └── audio_player_handler.dart  # Implementasi BaseAudioHandler
│       │   ├── di/
│       │   │   └── app_dependencies.dart      # DI container sederhana
│       │   └── theme/
│       │       ├── app_colors.dart     # Palet Emerald/Gold
│       │       └── app_theme.dart      # ThemeData light & dark
│       ├── data/
│       │   ├── datasources/
│       │   │   └── quran_api_client.dart  # API alquran.cloud + CDN URLs
│       │   └── models/
│       │       ├── ayah_model.dart
│       │       ├── reciter_edition_model.dart
│       │       └── surah_model.dart
│       └── features/
│           ├── home/
│           │   └── home_screen.dart    # UI Player dgn waveform
│           ├── player/
│           │   ├── bloc/
│           │   │   ├── player_cubit.dart
│           │   │   └── player_state.dart
│           │   └── widgets/
│           │       └── mini_player_bar.dart  # Mini player di bawah
│           ├── search/
│           │   ├── bloc/
│           │   │   ├── reciters_cubit.dart
│           │   │   └── reciters_state.dart
│           │   └── search_screen.dart  # Pencarian + riwayat
│           ├── shared/
│           │   └── widgets/
│           │       └── appbar_widget.dart
│           └── surahs/
│               ├── bloc/
│               │   ├── surahs_cubit.dart
│               │   └── surahs_state.dart
│               ├── surah_detail_screen.dart  # Tampilan per-ayat
│               └── surahs_screen.dart        # Daftar surah + search
├── test/
│   ├── core/                           # Test audio handler
│   ├── data/                           # Test model & API client
│   └── features/                       # Test cubit & screen
├── pubspec.yaml
├── analysis_options.yaml
├── flutter_launcher_icons.yaml
└── flutter_native_splash.yaml
```

---

## 🚀 Mulai

### Prasyarat

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.9.2 ke atas
- [Dart SDK](https://dart.dev/get-dart) 3.9.2 ke atas
- Android Studio / Xcode (buat build mobile)
- Device atau emulator Android 5.0+ atau iOS 12+

### Instalasi

```bash
# Clone repo
git clone https://github.com/yourusername/quran_music.git
cd quran_music

# Install dependencies
flutter pub get

# Generate konstanta asset (opsional)
flutter pub run build_runner build

# Jalanin di device
flutter run
```

### Jalanin di Platform Tertentu

```bash
# Android
flutter run -d android

# iOS
flutter run -d ios

# Web
flutter run -d chrome

# macOS Desktop
flutter run -d macos
```

---

## 📦 Build Production

### Android (APK / App Bundle)

```bash
# Build APK
flutter build apk --release

# Build App Bundle (buat Play Store)
flutter build appbundle --release
```

APK ada di `build/app/outputs/flutter-apk/app-release.apk`.

### iOS

```bash
# Build IPA
flutter build ios --release
```

Buka `ios/Runner.xcworkspace` di Xcode buat archive & distribute.

### Web

```bash
flutter build web --release
```

Output di `build/web/`.

### Desktop

```bash
# macOS
flutter build macos --release

# Windows
flutter build windows --release

# Linux
flutter build linux --release
```

---

## 🧪 Test

Proyek ini punya unit test buat models, API client, Cubits, dan widget test buat screen.

```bash
# Jalanin semua test
flutter test

# Jalanin test file tertentu
flutter test test/features/surahs/bloc/surahs_cubit_test.dart

# Jalanin test + coverage
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

### Struktur Test

```
test/
├── core/
│   └── theme/
│       ├── app_colors_test.dart
│       └── app_theme_test.dart
├── data/
│   ├── datasources/
│   │   └── quran_api_client_test.dart
│   └── models/
│       ├── ayah_model_test.dart
│       ├── reciter_edition_model_test.dart
│       └── surah_model_test.dart
├── features/
│   ├── home/
│   │   └── home_screen_test.dart
│   ├── player/
│   │   └── bloc/
│   │       ├── player_cubit_test.dart
│   │       └── player_state_test.dart
│   ├── search/
│   │   ├── bloc/
│   │   │   ├── reciters_cubit_test.dart
│   │   │   └── reciters_state_test.dart
│   │   └── search_screen_test.dart
│   └── surahs/
│       ├── bloc/
│       │   ├── surahs_cubit_test.dart
│       │   └── surahs_state_test.dart
│       └── surahs_screen_test.dart
├── helpers/
│   └── test_helpers.dart
└── widget_test.dart
```

---

## 🔗 API Reference

Aplikasi ini pake REST API gratis dari [alquran.cloud](https://alquran.cloud/api) buat metadata dan CDN [cdn.islamic.network](https://cdn.islamic.network) buat streaming audio.

### Endpoint yang Dipake

| Endpoint                                   | Method                    | Keterangan                           |
| ------------------------------------------ | ------------------------- | ------------------------------------ |
| `GET /v1/surah`                            | `fetchSurahs()`           | Ambil semua 114 surah                |
| `GET /v1/surah/{number}`                   | `fetchSurahAyahs(number)` | Ambil semua ayat dalam satu surah    |
| `GET /v1/edition?format=audio&language=ar` | `fetchReciters()`         | Ambil daftar edisi audio yg tersedia |

### URL CDN Audio

| Tipe             | Pola URL                                                                                  |
| ---------------- | ----------------------------------------------------------------------------------------- |
| Satu Surah Penuh | `https://cdn.islamic.network/quran/audio-surah/{bitrate}/{reciterCode}/{surahNumber}.mp3` |
| Per Ayat         | `https://cdn.islamic.network/quran/audio/{bitrate}/{reciterCode}/{ayahNumber}.mp3`        |

Default bitrate **128 kbps**.

---

## 🎙️ Daftar Qari

|  #  | Identifier              | Qari                       |
| :-: | ----------------------- | -------------------------- |
|  1  | `ar.abdulbasitmurattal` | Abdul Basit (Murattal)     |
|  2  | `ar.abdullahbasfar`     | Abdullah Basfar            |
|  3  | `ar.abdulsamad`         | Abdul Samad                |
|  4  | `ar.abdurrahmaansudais` | Abdurrahmaan As-Sudais     |
|  5  | `ar.ahmedajamy`         | Ahmed Al-Ajamy             |
|  6  | `ar.alafasy`            | Mishary Rashid Alafasy     |
|  7  | `ar.aymanswoaid`        | Ayman Sowaid               |
|  8  | `ar.hanirifai`          | Hani Ar-Rifai              |
|  9  | `ar.hudhaify`           | Ali Al-Hudhaify            |
| 10  | `ar.husary`             | Mahmoud Khalil Al-Husary   |
| 11  | `ar.husarymujawwad`     | Al-Husary (Mujawwad)       |
| 12  | `ar.ibrahimakhbar`      | Ibrahim Al-Akhbar          |
| 13  | `ar.mahermuaiqly`       | Maher Al-Muaiqly           |
| 14  | `ar.minshawi`           | Mohamed Siddiq Al-Minshawi |
| 15  | `ar.minshawimujawwad`   | Al-Minshawi (Mujawwad)     |
| 16  | `ar.muhammadayyoub`     | Muhammad Ayyoub            |
| 17  | `ar.muhammadjibreel`    | Muhammad Jibreel           |
| 18  | `ar.parhizgar`          | Parhizgar                  |
| 19  | `ar.saoodshuraym`       | Saood Ash-Shuraym          |
| 20  | `ar.shaatree`           | Abu Bakr Ash-Shatree       |

Semua qari bertipe `versebyverse` (file audio per-ayat), diambil dari edisi `ar.*` API.
