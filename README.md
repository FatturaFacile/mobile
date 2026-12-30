# FatturaFacile Mobile

[![CI](https://github.com/FatturaFacile/mobile/actions/workflows/build.yml/badge.svg)](https://github.com/FatturaFacile/mobile/actions/workflows/build.yml)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)

FatturaFacile Mobile is the cross-platform Flutter client for the [FatturaFacile ERP](https://github.com/FatturaFacile/FatturaFacile). It provides signed-in access to ERP modules and exchanges tenant-scoped data with the [`web-api`](https://github.com/FatturaFacile/web-api) REST API, with local SQLite storage and synchronization for offline use.

> **Status: early stage.** Authentication, local storage, synchronization, permissions, and many feature modules are implemented, but module maturity varies and the app has not been released.

## Overview

The app connects to the FatturaFacile backend as a tenant-scoped mobile ERP workspace. It combines online API operations with local SQLite-backed reads and writes so supported workflows remain usable when connectivity is limited.

## Key Features

- OAuth2 authorization code authentication with PKCE S256, Sanctum bearer tokens, secure token storage, tenant switching, and optional biometric/PIN session locking.
- Offline-first data access with Drift/SQLite, tenant-scoped entity records, FIFO sync outboxes, idempotency keys, delta pulls, and connectivity/app-lifecycle sync triggers.
- Role- and permission-aware module navigation, including an encrypted and hash-chained security audit queue and field-policy support.
- ERP modules for general ledger, analytical accounting, VAT, receivables, purchase requisitions and purchase orders, supplier rebates, project billing/EVM/portfolio, manufacturing, shop floor, WMS, inventory counts, field service, helpdesk, resource and shift planning, HSE, payroll vault, customer lifecycle, and AI/Copilot assistance.
- Localized Italian, English, German, and French interfaces, with static ARB resources and tenant/global translation dictionaries cached from the API.
- Platform support for Android, iOS, web, Windows, macOS, and Linux.
- The API contract and implementation mapping are documented in [docs/MAPPING.md](docs/MAPPING.md).

## Architecture & Tech Stack

- **Framework:** Flutter stable 3.50+ with Dart SDK `^3.13.5`.
- **State management:** Flutter Riverpod 3.5 providers and controllers.
- **Data:** Drift 2.36, generated Drift DAOs/tables, SQLite via `sqlite3_flutter_libs`, and a tenant-scoped local database.
- **Networking:** Dio 5.11 with bearer/tenant/locale headers, RFC 7807/Laravel error mapping, retry logic for safe requests, and API authentication handling.
- **Offline sync:** `SyncEngine` and `SyncOrchestrator` implement optimistic local writes, outbox flushing, idempotency, delta pulls, conflict handling, and feature-specific sync hooks.
- **Security:** `flutter_secure_storage`, PKCE helpers, local authentication, AES-GCM snapshot encryption, permission repositories/services, and an application session lock.
- **Architecture:** Clean Architecture-style feature layers with `domain`, `data`, and `presentation`; shared infrastructure lives in `lib/app`, `lib/core`, and `lib/design`.
- **Platform integrations:** geolocation, NFC, barcode/QR scanning, image capture, file sharing, printing, PDF generation, and push/notification payload handling are used by implemented modules.
- **UI/localization:** Material and Cupertino UI packages, `intl`, generated app localizations, and generated design tokens from the web frontend.

## Prerequisites

- Flutter stable channel, 3.50 or newer.
- Dart SDK `^3.13.5` (provided by the matching Flutter SDK).
- A running FatturaFacile [`web-api`](https://github.com/FatturaFacile/web-api) instance for authenticated and data-backed features.
- Platform toolchains:
  - Android: Android Studio/SDK and JDK 17; the Android project uses Gradle 9.9.4, Android Gradle Plugin 9.5.3, and Kotlin 2.5.0.
  - iOS or macOS: Xcode and CocoaPods.
  - Web: Chrome.
  - Windows: Visual Studio with the C++ workload.
  - Linux: Clang and CMake.

## Getting Started

Run all commands from the repository root.

```bash
git clone https://github.com/FatturaFacile/mobile.git
cd mobile

flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

The API address is configured at build/run time with `API_BASE_URL`; it defaults to `https://api.fatturafacile.eu`. There is no `.env` file or checked-in environment template.

```bash
# Run against a local API (Android emulator example)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Run on the default device
flutter run

# Run on web
flutter run -d chrome
```

Local signing or service configuration files are not required for development builds. The Android release configuration in the repository uses debug signing until release signing is configured.

## Testing & CI

The test suite mirrors the application structure under `test/`, including app flow, core infrastructure, security, synchronization, and feature tests. Run the local quality gate with:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
```

The `Build & Test` GitHub Actions workflow (`.github/workflows/build.yml`) runs on pushes and pull requests to `main` and `dev`. It checks out the repository, sets up the stable Flutter SDK, installs dependencies with the lockfile enforced, runs `flutter analyze`, and runs `flutter test --coverage`. SonarCloud analyses the repository via Automatic Analysis. `.github/workflows/telegram.yml` sends Telegram notifications for pushes and pull requests on `main`.

## Project Structure

```text
lib/
├── main.dart                 # Flutter entry point and database/provider initialization
├── app/                      # application widget, providers, routing, and session controller
├── core/                     # configuration, Drift database, Dio networking, security, sync, and localization
├── design/                   # generated design tokens (do not edit by hand)
├── features/                 # module implementations, typically split into domain/data/presentation
└── l10n/                     # ARB sources and generated localization classes
test/                         # app, core, and feature unit/widget tests
docs/MAPPING.md               # API, sync, and feature contract mapping
android/ ios/ linux/ macos/ web/ windows/  # platform hosts
.github/workflows/            # CI and notification workflows
```

## Related repositories

| Repository | Relation |
| :--- | :--- |
| [`web-api`](https://github.com/FatturaFacile/web-api) | Backend API (`/api/v1`, mobile endpoints under `/mobile`) |
| [`web-frontend`](https://github.com/FatturaFacile/web-frontend) | Web client; the design tokens come from it |
| [`FatturaFacile`](https://github.com/FatturaFacile/FatturaFacile) | Organization overview and repository map |

## License & Contributing

This project is licensed under the [MIT License](LICENSE).

`dev` is the default branch — open pull requests against `dev` (`main` is the release line). Both branches are protected by the `General` ruleset: squash merge only, linear history, signed commits, 1 approving code-owner review (`.github/CODEOWNERS`), CodeQL scanning, code quality checks, and code coverage (minimum 85%, max drop 1%).

No `CONTRIBUTING.md` file is currently present in this repository. Use the existing repository conventions and ensure formatting, analysis, and tests pass before submitting changes.
