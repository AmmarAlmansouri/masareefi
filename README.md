# مصاريفي (Masareefi)

A production-ready, offline-first personal expense tracker built with Flutter.
Arabic-first UI (RTL), Material 3, dark/light theming, monthly segmentation and
PDF/CSV reporting.

## Tech stack

- **State management:** `flutter_bloc` (Cubits)
- **Database:** Drift (SQLite) — fully offline & local-first
- **Charts:** `fl_chart`
- **Export:** `pdf` (Arabic/RTL report) + `printing`, `csv` + `share_plus`
- **Localization:** `flutter_localizations` + `intl` (Arabic locale)
- **Fonts:** `google_fonts` (Cairo)

## Architecture

Feature-first clean architecture:

- `lib/core/` — database, theme, constants, formatters, export services
- `lib/features/<feature>/data/` — local datasource + repository impl
- `lib/features/<feature>/domain/` — entities, repositories, use cases
- `lib/features/<feature>/presentation/` — cubits, screens, widgets

## Getting started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generate Drift code
flutter run
```

## PDF export (Arabic font)

The PDF report needs an Arabic TrueType font. Place these files in
`assets/fonts/` (see `assets/fonts/README.md`):

- `Cairo-Regular.ttf`
- `Cairo-Bold.ttf`

The rest of the app does not depend on these files; only PDF export does.

## Tests

```bash
flutter test
```

samples, guidance on mobile development, and a full API reference.
