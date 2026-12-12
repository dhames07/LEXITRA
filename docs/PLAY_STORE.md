# Google Play Store preparation

## Current technical baseline

- Flutter stable: 3.50.1 or later.
- Android `minSdk`: 24 (Android 7.0).
- Android `targetSdk`: 36 (Android 16).
- Application ID configured by the Android scaffold: `com.lexitra.wordadventure`.
- Version: `1.0.0`, build number `1` (increase build number for each upload).
- Release artifact: Android App Bundle (`.aab`).

Google Play's published policy states that, from 31 August 2026, new apps and updates must target Android 16 / API 36 or higher. Re-check the policy immediately before submitting because deadlines and exceptions can change.

## Store listing draft

**App name**  
LEXITRA: Word Puzzle Adventure

**Short description**  
Connect letters, uncover hidden words and train your brain with offline word puzzles.

**Full description**  
Step into LEXITRA, a fresh word adventure built for curious minds.

Connect letters on a glowing word wheel, discover hidden words and clear each puzzle at your own pace. Take on a daily challenge, beat the clock in Timed Rush, relax without a timer or test your vocabulary in Expert Mode. Prefer a grid? Switch to Word Search and uncover words hidden in rows and columns.

**Your word journey**
- Word Connect puzzles with tap and swipe controls.
- Daily, Timed, Relax and Expert game modes.
- Word Search grid challenges.
- Offline hints, word tips and a mini word-meaning guide.
- XP, levels, coins, achievements and daily streaks.
- Dark and light appearance.
- Progress saved on your device.

LEXITRA is designed to be playable offline. No account is required. The current version contains no ads or in-app purchases.

**Store listing note:** Remove or revise any claim above that does not match the final binary. This first build uses answer rows rather than a full crossword crossing grid and has a limited starter vocabulary pack.

## Artwork included

- App icon source: `assets/branding/app_icon_512.png` (512 × 512 PNG).
- Feature graphic: `assets/branding/feature_graphic_1024x500.png` (1024 × 500 PNG).

The Play Console may request phone screenshots and additional device-specific assets. Capture genuine screenshots from the final tested app; do not use mock UI images as if they were app screenshots.

## Release checklist

- [ ] Confirm `com.lexitra.wordadventure` is available and is the intended permanent application ID.
- [ ] Choose a legal publisher/developer name and a support email.
- [ ] Generate and safely back up a unique upload keystore. Do not commit it or its passwords to Git.
- [ ] Configure release signing using environment variables or a local untracked `key.properties` file.
- [ ] Run `flutter analyze` with no errors.
- [ ] Run `flutter test` and record the result.
- [ ] Test on physical devices across multiple screen sizes and at least one lower-memory device.
- [ ] Test offline launch, interrupted/restarted gameplay, daily date changes, hints, coins, app backgrounding and back navigation.
- [ ] Inspect the final merged Android manifest and confirm only necessary permissions are present.
- [ ] Build a signed release AAB with `flutter build appbundle --release`.
- [ ] Verify the AAB in Play Console's App Bundle Explorer / internal testing track.
- [ ] Host the final privacy policy on a public HTTPS page.
- [ ] Complete Data Safety based on the exact uploaded binary and every third-party SDK.
- [ ] Complete target audience, content rating, app access, ads and other declarations truthfully.
- [ ] Upload genuine screenshots, icon, feature graphic and listing copy.
- [ ] Test the Play internal testing release before production rollout.

## Signing outline

1. Generate an upload keystore locally using the official Android `keytool` utility. Keep the keystore and passwords in a secure backup.
2. Store `storeFile`, `storePassword`, `keyAlias` and `keyPassword` in a local `key.properties` file that is excluded from source control.
3. Add the release signing configuration to `android/app/build.gradle.kts` (the exact syntax can change with Gradle/Flutter templates).
4. Use Google Play App Signing when creating the Play Console app, and retain the upload key separately.

Never send signing keys, passwords or account credentials in chat or commit them to a public repository.

## Official references

- Flutter 3.50 release: https://flutter.dev/blog/whats-new-in-flutter-3-50
- Google Play target API requirements: https://support.google.com/googleplay/android-developer/answer/11926878
- Android Gradle Plugin/API compatibility: https://developer.android.com/build/releases/about-agp
- Android App Bundle overview: https://developer.android.com/guide/app-bundle
- Google Play Data Safety: https://support.google.com/googleplay/android-developer/answer/10787469
- AdMob policy centre: https://support.google.com/admob/answer/6128543
