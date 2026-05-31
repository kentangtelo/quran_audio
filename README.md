# 📖 Al-Quran Music

> **Al-Quran Audio Player** — A beautiful Flutter application for listening to Quran recitations from renowned reciters worldwide.

---

## 📱 Screenshots

> _Screenshots coming soon._

|                         Home                         |                    Search                     |                 Surahs                 |
| :--------------------------------------------------: | :-------------------------------------------: | :------------------------------------: |
| Player with waveform animation and playback controls | Search surahs and reciters with smart scoring | Browse all 114 surahs with detail view |

---

## ✨ Features

- **🎧 Full-Featured Audio Player** — Stream ayah-by-ayah recitation with play/pause, skip, seek, and progress tracking
- **🌊 Animated Waveform** — Beautiful emerald-to-gold sine-wave animation that pulses during playback
- **🔍 Smart Search** — Search surahs and reciters with a multi-field scoring algorithm (exact match, prefix match, substring, Arabic script)
- **📖 Surah Detail View** — Browse all 114 surahs and play individual ayahs with one tap
- **🎙️ 20 Reciters** — Curated list of renowned Qaris including Mishary Alafasy, Abdul Basit, Sudais, and more
- **🌙 Dark Mode** — Full light and dark theme support following system preference
- **🎨 Emerald & Gold Theme** — Elegant Quran-inspired color palette
- **🔊 Background Audio** — Playback continues in the background with lock screen and notification controls via `audio_service`
- **⚡ Bloc State Management** — Predictable state management with `flutter_bloc` (Cubit)

---

## 🛠 Tech Stack

| Category             | Technology                                                                                                   |
| -------------------- | ------------------------------------------------------------------------------------------------------------ |
| **Framework**        | [Flutter](https://flutter.dev) 3.9+                                                                          |
| **Language**         | [Dart](https://dart.dev) 3.9+                                                                                |
| **State Management** | [flutter_bloc](https://pub.dev/packages/flutter_bloc) 9.1+ (Cubit)                                           |
| **Audio Player**     | [just_audio](https://pub.dev/packages/just_audio) 0.9+                                                       |
| **Background Audio** | [audio_service](https://pub.dev/packages/audio_service) 0.18+                                                |
| **HTTP Client**      | [http](https://pub.dev/packages/http) 1.2+                                                                   |
| **Reactive Streams** | [rxdart](https://pub.dev/packages/rxdart) 0.28+                                                              |
| **Local Storage**    | [shared_preferences](https://pub.dev/packages/shared_preferences) 2.3+                                       |
| **Permissions**      | [permission_handler](https://pub.dev/packages/permission_handler) 12.0+                                      |
| **Testing**          | flutter_test, [mocktail](https://pub.dev/packages/mocktail), [bloc_test](https://pub.dev/packages/bloc_test) |

---

## 🏗 Architecture

The project follows a **feature-first, clean-layered architecture**:

```
┌─────────────────────────────────────────┐
│               App Layer                  │
│  bootstrap → router → shell → nav       │
├─────────────────────────────────────────┤
│            Features Layer                │
│  home/     search/     surahs/           │
│  player/   shared/                       │
│  (each with bloc/ + screens/widgets)     │
├─────────────────────────────────────────┤
│              Core Layer                  │
│  audio handler, DI, theme                │
├─────────────────────────────────────────┤
│              Data Layer                  │
│  API client, models (surah/ayah/reciter) │
└─────────────────────────────────────────┘
```

### Layer Responsibilities

| Layer        | Purpose                                                                                                                                      |
| ------------ | -------------------------------------------------------------------------------------------------------------------------------------------- |
| **App**      | Application bootstrap (`AppBootstrap`), routing (`AppRouter`), shell with bottom navigation (`AppShell`, `AppBottomNav`)                     |
| **Features** | Feature-specific UI and business logic. Each feature is self-contained with its own `bloc/` (Cubit + State) and screens/widgets              |
| **Core**     | Cross-cutting concerns: `AudioPlayerHandler` (audio_service integration), `AppDependencies` (DI container), `AppTheme`/`AppColors` (theming) |
| **Data**     | API client (`QuranApiClient`) and data models (`SurahModel`, `AyahModel`, `ReciterEditionModel`)                                             |

### State Management

All state is managed via **Cubits** (lightweight Bloc):

- `PlayerCubit` — Manages audio playback state, queue, and controls
- `SurahsCubit` — Loads and exposes the list of 114 surahs
- `RecitersCubit` — Loads and exposes the list of 20 curated reciters

---

## 📁 Project Structure

```
quran_music/
├── assets/
│   ├── audio/                          # Bundled audio files
│   └── images/                         # App icons and images
├── lib/
│   ├── main.dart                       # Entry point
│   ├── serapp/
│   │   └── app_assets.dart             # Generated asset constants
│   └── src/
│       ├── app/
│       │   ├── app.dart                # MaterialApp with theme
│       │   ├── app_assets.dart         # Asset path references
│       │   ├── app_bootstrap.dart      # Init & audio_service setup
│       │   ├── app_bottom_nav.dart     # 3-tab bottom navigation
│       │   ├── app_router.dart         # Route generation
│       │   ├── app_routes.dart         # Route name constants
│       │   └── app_shell.dart          # Shell with IndexedStack + BlocProviders
│       ├── core/
│       │   ├── audio/
│       │   │   └── audio_player_handler.dart  # BaseAudioHandler impl
│       │   ├── di/
│       │   │   └── app_dependencies.dart      # Simple DI container
│       │   └── theme/
│       │       ├── app_colors.dart     # Emerald/Gold palette
│       │       └── app_theme.dart      # Light & dark ThemeData
│       ├── data/
│       │   ├── datasources/
│       │   │   └── quran_api_client.dart  # alquran.cloud API + CDN URLs
│       │   └── models/
│       │       ├── ayah_model.dart
│       │       ├── reciter_edition_model.dart
│       │       └── surah_model.dart
│       └── features/
│           ├── home/
│           │   └── home_screen.dart    # Player UI with waveform
│           ├── player/
│           │   ├── bloc/
│           │   │   ├── player_cubit.dart
│           │   │   └── player_state.dart
│           │   └── widgets/
│           │       └── mini_player_bar.dart  # Persistent mini-player
│           ├── search/
│           │   ├── bloc/
│           │   │   ├── reciters_cubit.dart
│           │   │   └── reciters_state.dart
│           │   └── search_screen.dart  # Search with recent history
│           ├── shared/
│           │   └── widgets/
│           │       └── appbar_widget.dart
│           └── surahs/
│               ├── bloc/
│               │   ├── surahs_cubit.dart
│               │   └── surahs_state.dart
│               ├── surah_detail_screen.dart  # Ayah-by-ayah view
│               └── surahs_screen.dart        # Surahs list with search
├── test/
│   ├── core/                           # Audio handler tests
│   ├── data/                           # Model & API client tests
│   └── features/                       # Feature cubit & screen tests
├── pubspec.yaml
├── analysis_options.yaml
├── flutter_launcher_icons.yaml
└── flutter_native_splash.yaml
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.9.2 or later
- [Dart SDK](https://dart.dev/get-dart) 3.9.2 or later
- Android Studio / Xcode (for mobile builds)
- A device or emulator running Android 5.0+ or iOS 12+

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/quran_music.git
cd quran_music

# Install dependencies
flutter pub get

# Generate asset constants (optional)
flutter pub run build_runner build

# Run on a connected device
flutter run
```

### Running on Specific Platforms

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

## 📦 Building for Production

### Android (APK / App Bundle)

```bash
# Build APK
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

### iOS

```bash
# Build IPA
flutter build ios --release
```

Then open `ios/Runner.xcworkspace` in Xcode to archive and distribute.

### Web

```bash
flutter build web --release
```

The output is in `build/web/`.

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

## 🧪 Running Tests

The project includes unit tests for models, API client, Cubits, and widget tests for screens.

```bash
# Run all tests
flutter test

# Run a specific test file
flutter test test/features/surahs/bloc/surahs_cubit_test.dart

# Run tests with coverage
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

### Test Structure

```
test/
├── data/
│   ├── datasources/
│   │   └── quran_api_client_test.dart
│   └── models/
│       ├── ayah_model_test.dart
│       ├── reciter_edition_model_test.dart
│       └── surah_model_test.dart
├── core/
│   └── (audio handler tests)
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
└── widget_test.dart
```

---

## 🔗 API Reference

The app uses the free [alquran.cloud](https://alquran.cloud/api) REST API for metadata and the [cdn.islamic.network](https://cdn.islamic.network) CDN for audio streaming.

### Endpoints Used

| Endpoint                                   | Method                    | Description                  |
| ------------------------------------------ | ------------------------- | ---------------------------- |
| `GET /v1/surah`                            | `fetchSurahs()`           | Get all 114 surahs           |
| `GET /v1/surah/{number}`                   | `fetchSurahAyahs(number)` | Get all ayahs in a surah     |
| `GET /v1/edition?format=audio&language=ar` | `fetchReciters()`         | Get available audio editions |

### Audio CDN URLs

| Type        | URL Pattern                                                                               |
| ----------- | ----------------------------------------------------------------------------------------- |
| Full Surah  | `https://cdn.islamic.network/quran/audio-surah/{bitrate}/{reciterCode}/{surahNumber}.mp3` |
| Single Ayah | `https://cdn.islamic.network/quran/audio/{bitrate}/{reciterCode}/{ayahNumber}.mp3`        |

Default bitrate is **128 kbps**.

---

## 🎙️ Supported Reciters

|  #  | Identifier              | Reciter                    |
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

All reciters are `versebyverse` type (individual ayah audio files), fetched from the `ar.*` editions of the API.

---
