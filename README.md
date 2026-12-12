# LEXITRA — The Ultimate Word Adventure

LEXITRA is an original, offline-first Flutter word puzzle game. This repository contains the first playable application source, an Android project scaffold, an original icon and store feature graphic, a starter puzzle pack, and automated tests.

> **Build status:** Source project created. This execution environment does not have Flutter or Dart installed, so an Android APK/AAB could not be compiled or device-tested here. Run the checks below on a machine with Flutter 3.50.1 or later and Android SDK 36 before publishing.

## What is implemented

- Animated splash and first-run onboarding.
- Word Connect gameplay with a circular letter wheel. Tap individual letters or swipe across the wheel, then submit the word.
- Puzzle answer board with discovered words, progress feedback, shuffle, coin-priced/free-inventory hints, and a completion reward.
- Classic, Relax, Timed, Daily and Expert Word Connect modes.
- A separate Word Search mode. Tap the first and last letter of a horizontal or vertical word.
- Offline LEXI Coach with rules-based adaptive difficulty, strategy tips, and a compact built-in word-meaning dictionary.
- Local progress persistence, XP/player levels, coins, hint inventory, daily streak data, statistics and achievement milestones.
- Dark and light appearance.
- Original app icon and Play Store feature graphic.
- Automated tests are included for puzzle validation, duplicate prevention, catalog word construction, progress serialization and adaptive difficulty; they still need to be run on a Flutter machine.
- Ad and online AI gateway interfaces are present, but both remain inactive by default. No ad SDK, analytics SDK, login, network API or API key is included.

## Requirements

- Flutter **3.50.1 or later** (stable channel), Dart 3.14 or compatible SDK constraint.
- Android Studio with Android SDK Platform 36 and a JDK 17+ toolchain.
- An Android device or emulator running Android 7.0 / API 24 or newer.

The current Flutter 3.50 release notes describe the stable toolchain. Google Play's current requirement for new apps and updates is target API 36 or higher. See the links in `docs/PLAY_STORE.md`.

## First-time setup

1. Install Flutter and Android Studio. In a terminal, run:

   ```bash
   flutter doctor -v
   ```

   Resolve Android toolchain issues shown by `flutter doctor`.

2. From this project folder, run:

   ```bash
   flutter pub get
   ```

3. Generate a fresh Android Gradle wrapper/platform scaffold from the installed Flutter SDK:

   ```bash
   bash scripts/bootstrap_android.sh
   ```

   On Windows PowerShell, run:

   ```powershell
   .\scripts\bootstrap_android.ps1
   ```

   This script generates the Android Gradle wrapper using your local Flutter installation and preserves the custom launcher icons. It replaces only the `android/` directory with the Flutter-generated Android scaffold, so the Dart source and game assets are not touched.

4. Run static analysis and tests:

   ```bash
   flutter analyze
   flutter test
   ```

5. Run on a connected Android phone (enable Developer options and USB debugging first):

   ```bash
   flutter devices
   flutter run
   ```

   Or open the project in Android Studio and select the Android device as the run target.

## Build files

Debug APK for installation/testing:

```bash
flutter build apk --debug
```

Release APK (requires release signing configuration for a distributable build):

```bash
flutter build apk --release
```

Android App Bundle for Google Play (requires a valid release signing setup):

```bash
flutter build appbundle --release
```

Expected output path for an App Bundle:

```text
build/app/outputs/bundle/release/app-release.aab
```

**Do not share your keystore or passwords.** Use a unique upload key, store its passwords outside source control, and configure Play App Signing in Play Console. See `docs/PLAY_STORE.md`.

## Project structure

```text
lexitra/
├── android/                         # Android host project (regenerate wrapper locally)
├── assets/
│   ├── branding/                    # App icon and feature graphic
│   └── data/puzzle_pack.json        # Curated starter puzzle data
├── docs/                            # Architecture, privacy and release documentation
├── lib/
│   ├── app.dart                     # App shell and theme state
│   ├── main.dart                    # Startup and local progress load
│   ├── core/
│   │   ├── data/                    # Puzzle catalog and JSON pack loader
│   │   ├── engine/                  # Word validation and adaptive logic
│   │   ├── models/                  # Puzzle and progress models
│   │   ├── services/                # Local progress, AI/Ad gateway interfaces
│   │   └── theme/                   # Light/dark visual system
│   └── features/
│       ├── home/                    # Home and game-mode selection
│       ├── game/                    # Word Connect screen and letter wheel
│       ├── word_search/             # Tap-to-select grid mode
│       ├── coach/                   # Offline coach and mini dictionary
│       ├── profile/                 # Stats and achievements
│       ├── settings/                # Theme and privacy information
│       └── shop/                    # Coin-based hint pack
└── test/                            # Automated puzzle and progress tests
```

## Current content scope

The starter pack contains **20 curated standard puzzle seeds** plus **3 expert seeds**. Standard levels cycle through the pack with a level/run identifier; they are not 100+ unique authored levels yet. Add more unique items to `assets/data/puzzle_pack.json` to expand the content pack. The app validates that each answer can be made from the puzzle's letters before accepting the pack at startup.

## Important limitations before public release

- The board currently uses clean word-answer rows, not a fully interlocking crossword layout.
- Word Search currently supports straight horizontal/vertical selections by tapping start and end cells.
- The offline dictionary is intentionally small. Unknown definitions are reported as unavailable rather than invented.
- The adaptive coach is transparent rules-based logic, not a trained machine-learning model.
- Online AI and AdMob are not integrated. Their interfaces are disabled so no network calls or advertisements occur.
- No live Play Console listing, signing key, privacy/legal review, screenshots from a real device, or store review has been completed.

These are explicit scope limits, not hidden placeholder buttons. See the roadmap in `docs/ARCHITECTURE.md`, `docs/CONTENT_AUTHORING.md` and `docs/QA_RESULTS.md`.

## Build an APK in GitHub (without installing Flutter locally)

This project includes `.github/workflows/build-apk.yml`.

1. Upload the extracted `lexitra` project to a GitHub repository.
2. Open the repository's **Actions** tab.
3. Select **Build LEXITRA APK** and press **Run workflow**.
4. Wait for the workflow to finish. It runs analysis and tests before building.
5. Open the completed workflow run and download the `LEXITRA-debug-apk` artifact.
6. Extract the artifact ZIP; it contains `app-debug.apk`. Transfer it to your Android phone and install it, allowing installation from that source if Android asks.

This produces a debug APK for personal testing, not a signed Play Store release. If a workflow step fails, share its error log so it can be fixed.
