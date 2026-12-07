# RAAY Architecture

## Overview

RAAY is a modular Flutter (Android) application using **Riverpod** for state/dependency injection, **GoRouter** for declarative navigation and deep links, and an abstract repository layer that switches cleanly between **Mock Mode** (default) and **Firebase Mode** (`--dart-define=BACKEND=mock|firebase`).

```mermaid
flowchart TD
  UI["Flutter UI (Screens 01-22, U1-U6)"] --> Riverpod["Riverpod Providers & Notifiers"]
  Riverpod --> Repos["Abstract Repositories (Auth, Survey, Response, Wallet, Template, Share, AI)"]
  Repos -->|BACKEND=mock| Mock["MockStore (Seeded JSON + SharedPreferences)"]
  Repos -->|BACKEND=firebase| Firebase["Firebase Auth + Firestore + Cloud Functions + App Check"]
  UI --> DS["Indigo Calm Design System (lib/core/widgets & theme)"]
  UI --> L10N["Localization (en / ur RTL)"]
```

## Package Justifications (Section 8.8)

| Package | Purpose |
|---|---|
| `flutter_riverpod` | Compile-safe state management and repository DI (`mock` vs `firebase`) |
| `go_router` | Typed route map (01–22, U1–U6), bottom-bar `ShellRoute`, auth guards, deep links |
| `shared_preferences` | Local JSON persistence in mock mode and non-sensitive answer draft auto-resume |
| `flutter_secure_storage` | Encrypted device storage for sensitive session data in Firebase mode |
| `fl_chart` | Results summary quality donut chart and response visualizations |
| `qr_flutter` | Generating survey share QR codes locally without external APIs |
| `share_plus` + `path_provider` | Native Android share sheet for survey links, QR, and formula-safe CSV exports |
| `crypto` | HMAC-SHA256 device/IP hashing and iterated slow passcode hashing |
| `flutter_localizations` + `intl` | English (`en`) and Urdu (`ur`, RTL) ARB localization |
| `mocktail` | Unit/widget test mocking |
