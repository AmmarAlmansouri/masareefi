# مصاريفي (Masareefi)

A production-ready, offline-first personal expense tracker built with Flutter.
Arabic-first UI (RTL), Material 3, dark/light theming, monthly segmentation,
filterable reports and PDF/CSV export.

## Features

### Monthly dashboard

- Swipe between months (RTL-aware page navigation) or use the header arrows.
- Summary cards for the month total, daily average and top spending category.
- Interactive pie chart with a per-category legend and amounts.
- Transaction list with category, note, date/time and amount.

### Expenses

- Add or edit an expense with amount, category, optional note and date/time.
- Amount and category validation, quick category picker.
- Delete an expense via swipe-to-delete or the row's overflow menu, with a
  confirmation dialog.

### Categories

- Six seeded categories: مأكولات، مواصلات، فواتير، تسوق، صحة، أخرى.
- Create custom categories with a name, one of 10 colors and one of 16 icons.
- Edit the name, color and icon of any category.
- Custom categories can be deleted, but not while they still contain expenses.

### Reports

- Date-range presets: this month, last month, last 3 months, this year, all
  time, or a custom range.
- Multi-select category filter with one-tap reset.
- Period summary, spending chart and filtered transaction list.
- Export the filtered result as:
  - **PDF** — Arabic/RTL report with summary, top category and transaction table.
  - **CSV** — UTF-8 with a BOM so Excel renders Arabic correctly.
- Files are shared through the system share sheet.

### Settings

- Currency: US Dollar (USD), Saudi Riyal (SAR) or Yemeni Rial (YER, default).
- Theme: system, light or dark.
- Both preferences are stored locally.

### App shell

- Arabic locale and RTL layout, Material 3 theming (deep-teal seed) with Cairo
  typography, and dark/light support.
- The Android launcher label and iOS display name are both **مصاريفي**.
- Launcher icon source lives in `assets/icon/`.

## Tech stack

- **State management:** `flutter_bloc` (Cubits) + `equatable`
- **Database:** Drift (SQLite) — fully offline & local-first
- **Charts:** `fl_chart`
- **Export:** `pdf` (Arabic/RTL report) + `printing`, `csv` + `share_plus`
- **Localization:** `flutter_localizations` + `intl` (Arabic locale)
- **Fonts:** `google_fonts` (Cairo), bundled Cairo TTFs for PDF export

### Toolchain notes

- Built and tested with **Flutter 3.22.2 / Dart 3.4.3** (`environment` allows
  Dart `>=3.4.3 <4.0.0`).
- `sqlite3_flutter_libs` is pinned to `0.5.24` and `build_runner` to `2.4.x`
  because newer versions require newer SDK/toolchain versions than the AGP
  7.3 / Gradle 7.6 setup used by Flutter 3.22.

## Architecture

Feature-first clean architecture:

- `lib/core/` — database, theme, constants, formatters, export services
- `lib/features/<feature>/data/` — local datasource + repository implementation
- `lib/features/<feature>/domain/` — entities, repositories, use cases,
  aggregations
- `lib/features/<feature>/presentation/` — cubits, screens, widgets

```
lib/
├── app.dart                 # DI (MultiBlocProvider), localization, theming
├── main.dart                # opens AppDatabase and runs the app
├── core/
│   ├── constants/           # currencies, seeded categories, palettes
│   ├── database/            # Drift database (+ generated .g.dart)
│   ├── services/            # PDF, CSV and share/export services
│   ├── theme/               # Material 3 light/dark themes
│   └── utils/               # Arabic date/currency formatters
└── features/
    ├── expense/             # expenses, categories, reports, dashboard
    └── settings/            # currency and theme preferences
```

The domain layer keeps icon and color values as plain integers so it stays
independent of Flutter's `IconData`/`Color` types. `ExpenseAggregator` holds the
pure grouping, filtering and summary logic used by the Cubit.

## Getting started

Requirements: Flutter 3.22+ (Dart 3.4.3+) and, for Android builds, a working
Android toolchain (`flutter doctor`).

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generate Drift code
flutter run
```

Re-run `build_runner` whenever you change a Drift table. Do not edit
`lib/core/database/app_database.g.dart` by hand.

## Data & privacy

- Data is stored in a local SQLite database (`masareefi.sqlite`) in the app
  documents directory via Drift.
- The app has no accounts, ads, analytics or cloud sync; expense data stays on
  the device.
- `google_fonts` may fetch the Cairo font on first run and cache it. To make
  font loading fully offline, bundle the font under `assets/google_fonts/`
  (the path `google_fonts` looks for) or register it as an app font family.
- Clearing app data or uninstalling removes the database; there is no built-in
  backup/restore yet.

## PDF & CSV export

The PDF report embeds the Arabic-capable Cairo fonts already bundled in
`assets/fonts/` and declared in `pubspec.yaml`:

- `assets/fonts/Cairo-Regular.ttf`
- `assets/fonts/Cairo-Bold.ttf`

If these files are removed, PDF export shows a clear error asking you to add
them back. CSV export prepends a UTF-8 byte order mark so spreadsheet apps
(especially Excel) render Arabic text instead of mojibake.

## Tests

```bash
flutter test
```

The suite covers month math, expense aggregation/filtering, RTL month
navigation, CSV BOM/Arabic encoding and PDF generation with the bundled fonts.

## Building a release APK

```bash
# Single APK for all phone types (simplest to share)
flutter build apk --release

# Smaller per-architecture APKs (recommended for sharing directly)
flutter build apk --release --split-per-abi
```

Outputs land in `build/app/outputs/flutter-apk/`:

- `app-release.apk`
- `app-arm64-v8a-release.apk` — almost all modern phones
- `app-armeabi-v7a-release.apk` — older devices
- `app-x86_64-release.apk` — emulators

Before publishing to a store, note that the release build currently uses the
debug signing key (see `android/app/build.gradle`) and the application ID is
still `com.example.masareefi`. Configure proper release signing and a unique
application ID first.

## Known limitations

- One currency at a time; no currency conversion or per-expense currencies.
- No budgets, recurring expenses, authentication, cloud sync or backup.
- UI strings are Arabic only (the app is locked to the Arabic locale).
