# Campus Access Guide

[![Flutter CI](https://github.com/yunusemrekayadev/campus-access-guide/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yunusemrekayadev/campus-access-guide/actions/workflows/ci.yml)

Find which campus entrances have step-free access and which buildings list a lift. Project 05 in the Flutter portfolio runs offline with a bundled fictional campus. Its entrance information describes the demo dataset.

## Screenshots

### English

| Map | Building list | Building details | Settings |
| --- | --- | --- | --- |
| <img src="docs/screenshots/campus-map.png" alt="Light English schematic campus map with a step-free building selected" width="200"> | <img src="docs/screenshots/building-list.png" alt="Light English building list with step-free badges" width="200"> | <img src="docs/screenshots/campus-entrances.png" alt="Light English Library details with a step-free ramp entrance and a stepped entrance" width="200"> | <img src="docs/screenshots/settings.png" alt="Light English Settings with appearance and language controls" width="200"> |
| <img src="docs/screenshots/campus-map-dark.png" alt="Dark English schematic campus map with a step-free building selected" width="200"> | <img src="docs/screenshots/building-list-dark.png" alt="Dark English building list with step-free badges" width="200"> | <img src="docs/screenshots/campus-entrances-dark.png" alt="Dark English Library details with a step-free ramp entrance and a stepped entrance" width="200"> | <img src="docs/screenshots/settings-dark.png" alt="Dark English Settings with appearance and language controls" width="200"> |

### Türkçe

| Map | Building list | Building details | Settings |
| --- | --- | --- | --- |
| <img src="docs/screenshots/campus-map-tr.png" alt="Light Turkish schematic campus map with a step-free building selected" width="200"> | <img src="docs/screenshots/building-list-tr.png" alt="Light Turkish building list with step-free badges" width="200"> | <img src="docs/screenshots/campus-entrances-tr.png" alt="Light Turkish Library details with a step-free ramp entrance and a stepped entrance" width="200"> | <img src="docs/screenshots/settings-tr.png" alt="Light Turkish Settings with appearance and language controls" width="200"> |
| <img src="docs/screenshots/campus-map-tr-dark.png" alt="Dark Turkish schematic campus map with a step-free building selected" width="200"> | <img src="docs/screenshots/building-list-tr-dark.png" alt="Dark Turkish building list with step-free badges" width="200"> | <img src="docs/screenshots/campus-entrances-tr-dark.png" alt="Dark Turkish Library details with a step-free ramp entrance and a stepped entrance" width="200"> | <img src="docs/screenshots/settings-tr-dark.png" alt="Dark Turkish Settings with appearance and language controls" width="200"> |

The screenshots are rendered at 390 × 844 logical pixels with the bundled demo campus and one saved favorite.

## Features

- Select a building on the schematic map or browse the same buildings in a text list.
- Search English and Turkish building names, and combine the step-free and Favorites filters.
- See named entrances, ramp and lift information, and the location of the selected building's entrances.
- Save favorite buildings on the device.
- See the number of buildings, step-free entrances, and saved favorites at the top of the guide.
- Switch between English and Türkçe and between Light, Dark, and System appearance.

## Design and theming

The interface uses Material 3 with a custom light and dark theme in `lib/core/theme.dart`. Both themes follow the system setting by default and can be fixed to Light or Dark in Settings.

| Role | Light | Dark | Used for |
| --- | --- | --- | --- |
| Primary (indigo) | `#4F46E5` | `#A5B4FC` | Navigation, selection, the selected building on the map |
| Secondary (violet) | `#7C3AED` | `#C4B5FD` | Gradient accent and selected filter chips |
| Step-free (emerald) | `#059669` | `#34D399` | Step-free entrances, badges, and map markers |
| Steps (amber) | `#D97706` | `#FBBF24` | Entrances with steps and their map markers |
| Surface | `#F6F6FC` | `#0B0C1A` | Page background |

- **One meaning per color.** Emerald always means step-free and amber always means steps, on the map, in the list badges, and on the entrance cards. The map also uses shape (circle or square), so the meaning does not rely on color alone.
- **`CampusPalette` theme extension.** Access colors, the hero gradient, and the map ground and grid colors live in a `ThemeExtension`, so every widget reads them from the theme and they animate between light and dark.
- **Shared components.** `HeroBanner`, `HeroStat`, `StatCard`, `IconTile`, `SectionHeader`, `MessageCard`, and `ErrorNotice` in `campus_widgets.dart` keep the guide, details, and settings screens consistent.
- **Shapes and type.** Cards use 24 px corners with a hairline outline instead of elevation, buttons and inputs use 16 px corners, and headings use heavier Roboto weights.
- **Accessibility.** The map keeps its semantic labels and the text list alternative. Figures in the summary cards are merged into single screen-reader nodes, and the entrance and favorite errors are announced as live regions.

## Technology choices

| Technology | Reason |
| --- | --- |
| Flutter and Material 3 | Support responsive layouts, labeled controls, and a text alternative to the map. |
| ObjectBox | Stores buildings and entrances with typed relationships and imports catalog changes in a single transaction. |
| Bundled GeoJSON | Carries the initial footprints, entrance points, and labels without tile downloads or location permissions. |
| Provider and get_it | Keep the selected catalog and favorites available across screens and support repository substitution in widget tests. |
| go_router | Defines the guide, building details, and Settings routes. |
| SharedPreferencesAsync | Persists appearance and language separately from the catalog. |

## Architecture

```mermaid
flowchart TD
    GEO["Bundled campus.geojson"] --> PARSER["Catalog validation"]
    PARSER --> IMPORT["Transactional catalog import"]
    IMPORT --> BOX[("ObjectBox")]
    UI["Map, building list, and details"] --> CTRL["Provider controller"]
    CTRL --> CONTRACT["CampusRepository and typed results"]
    BOX --> REPO["ObjectBox repository"]
    REPO -. implements .-> CONTRACT
    SETTINGS["Appearance and language"] --> PREFS[("SharedPreferencesAsync")]
```

```text
.
├── .github/workflows/ci.yml
├── android/
├── ios/
├── assets/campus.geojson
├── docs/screenshots/
├── integration_test/campus_flow_test.dart
├── lib/
│   ├── core/
│   ├── features/campus/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── l10n/
│   ├── objectbox-model.json
│   ├── objectbox.g.dart
│   ├── campus_app.dart
│   └── main.dart
├── test/
├── tool/check_coverage.dart
├── pubspec.yaml
└── pubspec.lock
```

## Database and map data

The app opens an ObjectBox store in the application support directory and imports `assets/campus.geojson` on the first launch. The asset uses GeoJSON longitude–latitude coordinates, one outer polygon ring per building, and point features for individual entrances. The map projects these geometries to a local schematic viewport. [GeoJSON specification](https://www.rfc-editor.org/rfc/rfc7946)

| ObjectBox entity | Stored data |
| --- | --- |
| `BuildingRecord` | Numeric ObjectBox ID, unique stable code, bilingual names, abbreviation, footprint, and favorite flag. |
| `EntranceRecord` | Unique stable code, bilingual names, position, access type, lift flag, and a `ToOne<BuildingRecord>` link. |
| `CatalogRevision` | The installed catalog revision. |

`BuildingRecord.entrances` is the inverse relationship to `EntranceRecord.building`. Imports are skipped at the installed revision. A newer revision updates buildings by stable code, preserves their favorites, rebuilds entrance links, and removes entries absent from the new catalog. The import commits all changes together. Keep the generated `objectbox-model.json` in Git to preserve ObjectBox schema IDs. [ObjectBox relationships](https://docs.objectbox.io/relations)

## Install and run

Use Flutter **3.47.7**, Dart **3.13.5**, and the locked stable **ObjectBox 5.3.2** packages. The lockfile keeps the generator and build runner compatible. Android requires its SDK and a device or emulator. iOS requires macOS, Xcode, and a Runner signing team for physical devices.

```bash
git clone https://github.com/yunusemrekayadev/campus-access-guide.git
cd campus-access-guide
flutter pub get --enforce-lockfile
flutter gen-l10n
flutter run
```

When editing ObjectBox entities, regenerate the bindings with `dart run build_runner build`. When editing the demo campus, increment the GeoJSON revision and keep existing building codes stable.

## Tests and CI

```bash
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart
flutter test integration_test -d emulator-5554
flutter build apk --debug
```

Use the device ID reported by `flutter devices`. Host tests cover GeoJSON validation, map and list navigation, filtering, favorites, localization, and error recovery. Android integration tests open native ObjectBox, reopen a favorite from disk, and verify that a catalog refresh preserves it and removes obsolete entrance links. CI checks generated bindings and enforces **60%** application line coverage.

`main`, `dev`, and `test` have matching GitHub Environments. Successful workflow runs publish an Android debug APK artifact and register the corresponding preview. Commits follow Conventional Commits.

## Engineering skills demonstrated

GeoJSON validation and projection, ObjectBox relations, atomic catalog refreshes, screen-reader labels, and offline Flutter UI with durable favorites.

## Roadmap

- Import a verified campus dataset with a source and date for each access record.
- Add indoor floor maps where source data is available.

## License

[MIT](LICENSE)
