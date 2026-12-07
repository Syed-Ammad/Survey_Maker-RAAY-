# RAAY – Architectural & Design Decisions

This file records choices made where [RAAY_AGENT_BRIEF.md](../RAAY_AGENT_BRIEF.md) left room for defaults or operational details.

## Milestone 0

1. **Brief file location:** Kept `RAAY_AGENT_BRIEF.md` untouched at the repository root per project rule ("Do not overwrite or delete my original Markdown instructions"), and pointed `AGENTS.md` directly to `RAAY_AGENT_BRIEF.md`.
2. **Android `applicationId`:** Set to `com.example.raay` (brief default) for Milestone 0; easy to update before store/release signing.
3. **Repository license:** Chosen `MIT` per brief default.
4. **Default backend:** `--dart-define=BACKEND=mock` is the default (`const String.fromEnvironment('BACKEND', defaultValue: 'mock')`) so the app and APK always build and run without external credentials.
5. **Certificate pinning:** Out of scope per brief Section 8.4; relies on Android `usesCleartextTraffic="false"` and platform TLS validation in Firebase mode.
6. **Fonts:** Bundle `Inter` (OFL) for Latin UI and `Noto Naskh Arabic` (OFL) for Urdu fallback so typography stays offline-ready with zero runtime font network fetches.
7. **Theme & Localization architecture:** All color, typography, spacing, and radius tokens live in `lib/core/theme/` (`AppColors`, `AppTypography`, `AppSpacing`, `AppTheme`) with `ThemeExtension` / `ColorScheme` wiring. User-visible strings go through Flutter `gen-l10n` (`lib/l10n/app_en.arb`, `app_ur.arb`).

## Milestone 1

1. **Design system gallery route:** Added `/gallery` (reachable in debug/development via `/settings` or direct route when needed, or as the initial placeholder home CTA in Milestone 0/1) to inspect every core component state (`RaayButton`, `RaayCard`, `RaayHeroCard`, `RaayTag`, `RaayChip`, `RaayTextField`, `RaayToggle`, `RaayRadioCard`, `RaayStepper`, `RaayProgressBar`, `RaayBottomBar`, `RaayTopBar`, `RaayEmptyState`, `RaayErrorState`, `RaayOfflineBanner`, `RaaySkeleton`, `RaayToast`, `RaaySheet`, `RaayConfirmDialog`).
2. **Motion & reduced-motion:** Navigation and feedback transitions respect `MediaQuery.disableAnimationsOf(context)` (`animate: false` / zero duration when system "remove animations" is enabled).
3. **Button & tap targets:** Enforced minimum 48x48 dp tap targets across icon buttons, chips, bottom-bar items, toggles, and steppers; primary CTA height defaults to 52 dp and secondary/standard buttons to 48 dp.
