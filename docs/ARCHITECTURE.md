# Architecture and first-release design

## 1. Product architecture

LEXITRA is a local-first Flutter application split into four layers:

```text
Presentation (features/*)
  Splash, Onboarding, Home, Word Connect, Word Search, Coach, Profile, Settings, Tool Shop
                         |
                         v
Domain (core/engine/* and core/models/*)
  PuzzleEngine | AdaptiveEngine | OfflineLexicon | Puzzle / Progress models
                         |
                         v
Data and device services (core/data/* and core/services/*)
  JSON puzzle pack | SharedPreferencesAsync progress store
  DisabledAdGateway | OfflineCoachGateway
                         |
                         v
Android host
  Flutter 3.50+ | Android API 36 target | min API 24
```

The game does not require a user account, backend, internet connection or paid API. Progress is saved locally as versioned JSON in Android shared preferences. This is appropriate for non-critical game progress; it is not a secure vault for secrets.

## 2. Visual identity

- **Name:** LEXITRA — The Ultimate Word Adventure.
- **Brand idea:** a word path / letter orbit, represented by a bold L and a circular ring.
- **Palette:** midnight navy `#12172B`, deep indigo `#1B2340`, violet `#8A72F7`, mint `#53D6B1`, warm gold `#F4C96B`, coral `#FF8C87`.
- **Typography:** platform sans-serif with bold weight, compact uppercase labels and restrained letter spacing.
- **Surface language:** rounded 16–25 px cards, clear spacing, limited gradients, high-contrast word cells and large wheel targets.
- **Brand assets:** `assets/branding/app_icon_512.png` and `assets/branding/feature_graphic_1024x500.png`.

## 3. Gameplay loop

1. Player chooses Classic, Relax, Timed, Daily, Expert or Word Search.
2. A curated puzzle supplies a letter set and answer list.
3. Player taps letters or drags across the circular wheel to form a candidate.
4. `PuzzleEngine` normalizes the guess, checks minimum length, checks available letter counts (including multiplicity), and checks the puzzle answer set.
5. Correct words fill their answer row and increase progress. Invalid and duplicate guesses show distinct feedback.
6. Hints reveal one remaining answer and consume one inventory credit or 45 coins.
7. When all target words are found, the app awards coins and XP and persists the next level.
8. Daily challenge progress updates the local streak once per calendar day.

The first board is an answer-row board rather than a full crossing crossword. This keeps the word validation and completion loop testable while a true interlocking grid generator is a next engineering milestone.

## 4. Puzzle content and integrity

`assets/data/puzzle_pack.json` is the shipped starter content pack. `PuzzleCatalog.load()` validates each puzzle's basic shape and confirms that every answer can be formed from the provided letter multiset. It drops malformed entries and retains the embedded pack as a fallback if the asset is missing or invalid. Answers are deduplicated before board creation.

Starter content: 20 standard puzzle seeds and 3 expert seeds. The standard campaign repeats the curated seeds in later runs with different IDs; that gives a continuous playable loop but does not make those repeated runs unique authored content. Expanding to hundreds of genuinely different puzzles requires adding more quality-checked answer sets.

## 5. Smart Coach and adaptive difficulty

The current coach is deliberately described as **offline rules-based intelligence**, not generative AI:

- Performance signal: correct/incorrect answers, hint usage, and coarse elapsed-time input.
- Difficulty heuristic: high accuracy and low hint use recommends a harder tier; repeated mistakes or frequent hints recommend an easier tier.
- Coaching text: targeted advice about word endings, changing starting letters and finding short words first.
- Word meanings: a bundled, curated mini dictionary. Unknown terms return an explicit not-found response.

`CoachGateway` defines the provider boundary. `OfflineCoachGateway` is available as a provider boundary; the current Coach screen uses the same rules engine directly. A later remote provider must call a developer-owned HTTPS backend; the mobile app must never contain a provider secret. The backend must enforce authentication/rate limits, validate prompts and avoid sending personal information by default.

## 6. Progression and economy

- XP increases the displayed player level every 250 XP.
- Level completion gives a base reward plus a per-word reward.
- First daily completion of the local date gives a daily bonus and updates the streak.
- The first launch grants 120 coins and 2 hint credits.
- One hint costs 45 coins when the inventory is empty.
- A pack of 3 additional hints costs 90 coins.
- There are no real-money purchases, paid power-ups or pay-to-win gates in this build.

All rewards are local-only and can be modified by a user who controls their device. The economy is not suitable for cash-value prizes or competitive rankings without server-side validation.

## 7. Monetization boundary

`DisabledAdGateway` always returns `unavailable` and does not display or simulate ads. To add AdMob safely later:

1. Add the official Google Mobile Ads Flutter plugin at a version compatible with the then-current Flutter/Android toolchain.
2. Integrate Google User Messaging Platform / required consent before requesting ads in regions where consent is required.
3. Use official test ad unit IDs in development, then replace them with account-owned production IDs through release configuration.
4. Show rewarded ads only after a user explicitly chooses a reward; grant the reward only after the SDK confirms completion.
5. Gate interstitials between levels, apply conservative frequency caps, and never show them during active gameplay.
6. Update the privacy policy and Play Console Data Safety form to match the actual SDK's collection/sharing behavior.

## 8. Key technical risks and mitigations

| Risk | Mitigation in this build | Remaining work |
|---|---|---|
| Invalid puzzle data | Startup validation checks answer-letter multiplicity; unit test exercises every shipped answer | Add editorial word-quality review and expanded locale dictionaries |
| Duplicate guesses | Engine tracks found answers and returns a separate duplicate result | Persist per-level state if mid-puzzle resume is required |
| Lost progress | Versioned JSON local persistence | Consider database migration strategy for large profiles |
| Fake AI claims | Coach is explicitly rules-based and offline | Secure backend required for optional generative AI |
| Accidental ad clicks | No ads or ad SDK included | Consent and layout review if AdMob is introduced |
| Android policy changes | Current scaffold targets API 36 | Re-check Play policy at every release |
| Build-tool drift | Android scaffold bootstrap uses installed Flutter SDK template | Run `flutter analyze`, `flutter test`, emulator and device matrix before release |

## 9. Suggested production roadmap

1. **Release hardening:** run analyzer/tests on Flutter 3.50.1+, verify all screen layouts, persistence and lifecycle behavior on low-end devices.
2. **Content expansion:** author and validate 100–300 unique puzzle sets; add language packs and editorial dictionary review.
3. **Crossword grid:** introduce a deterministic crossing placer with collision checks and a placement-validation test suite.
4. **Word Search polish:** highlight every path, support drag-to-select, reverse/diagonal directions and accessibility labels.
5. **Accessibility:** reduced motion, larger text checks, colour contrast, semantics for custom wheel nodes and haptic preference.
6. **Monetization:** optional rewarded ads behind consent and remote configuration after an ad-policy review.
7. **Online AI (optional):** secure backend adapter, request budget, timeouts, abuse controls and offline fallback.
