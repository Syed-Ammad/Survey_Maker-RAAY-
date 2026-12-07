# RAAY (رائے) – Android Survey Maker App

RAAY is an Android survey application built with **Flutter**, **Riverpod**, **GoRouter**, and **Firebase** (with a full offline **Mock Mode** as the default backend). It helps students and researchers collect genuine, quality-checked survey responses through a credit **Exchange** community or simulated **Paid** campaigns.

## Key Features
- **Indigo Calm Design System:** Material 3 custom theme, WCAG 2.2 AA contrast verified, 48 dp tap targets, 200% text scaling, and English / Urdu (`ur` RTL) localization.
- **3 Creation Methods:** Manual builder (with drag reorder, 5s auto-save, and insertable optional demographics block), 6 ready-made templates, and AI draft generation with 1-step re-prompt undo history.
- **Quality Checks & Human Review:** Flags `TOO_FAST`, `ATTENTION_FAIL`, `STRAIGHT_LINING`, `DUPLICATE_DEVICE`, `DUPLICATE_TEXT`, and warning-only `NETWORK_SIGNAL`. Never auto-rejects — researchers review flags and respondents can appeal.
- **Results & Sharing:** Quality donut chart, per-question distribution charts, accessible table-view toggle, formula-injection-safe CSV export, QR code sharing, and invite-only hashed passcodes.

## What Is Real vs Simulated
- **Real:** All 28 screens (`01`–`22`, `U1`–`U6`), Indigo Calm design system, English/Urdu RTL switching, local persistence (`SharedPreferences`), quality checks, CSV formula-injection neutralization, Firestore security rules, and TypeScript Cloud Functions.
- **Simulated (Portfolio Demo):** Paid survey pricing & demo wallet, Rs 100 welcome bonus credits, demo payouts (Easypaisa/JazzCash/Bank — no real money moves), SMS OTP in mock mode (fixed code `123456`), and rule-based AI draft generation when no Gemini secret is configured.

## Quick Start (Mock Mode — 3 Commands)

```bash
flutter pub get
flutter gen-l10n
flutter run --dart-define=BACKEND=mock
```

## Build Release APK

```bash
chmod +x scripts/build_apk.sh
./scripts/build_apk.sh mock
# Output: build/app/outputs/flutter-apk/app-release.apk
```

## Testing & Quality Gates

```bash
flutter analyze
flutter test
```

## Firebase Mode (Optional)
1. Place your Firebase Android config in `android/app/google-services.json` (gitignored).
2. Deploy rules and functions:
   ```bash
   cd functions && npm ci && npm run build
   firebase deploy --only firestore:rules,firestore:indexes,functions
   ```
3. Run with `--dart-define=BACKEND=firebase`.

## Documentation
- [Architecture](docs/ARCHITECTURE.md)
- [Security & Threat Model](docs/SECURITY.md)
- [Decisions Log](docs/DECISIONS.md)
- [Project Brief](RAAY_AGENT_BRIEF.md)

## Credits & License
Original implementation inspired by ideas from Formbricks, SurveyJS, LimeSurvey, OpnForm, ODK Collect, and Jetsurvey. Bundled fonts: `Inter` and `Noto Naskh Arabic` (SIL OFL 1.1). Licensed under [MIT](LICENSE).
