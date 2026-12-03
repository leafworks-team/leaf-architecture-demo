# Leaf Architecture Demo

A reference photo app showing how to build on [leaf-architecture](https://github.com/leafworks-team/leaf-architecture): Clean Architecture layers, Riverpod-based MVVM screens, Riverpod-only dependency injection, Retrofit networking, Drift local SQLite storage, Riverpod `Mutation` actions, `go_router` deep-link routes, `ThemeExtension` design tokens, and responsive two-pane layouts. It lists photos from the [Unsplash API](https://unsplash.com/developers).

**English** · [한국어](README.ko.md)

The rules this app follows are documented in the package's [architecture guide](https://github.com/leafworks-team/leaf-architecture/blob/main/ARCHITECTURE.md).

## Requirements

- Flutter 3.47.5 or later (Dart 3.13.4)
- An Unsplash access key ([create an app](https://unsplash.com/oauth/applications))

## Getting started

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build

cp config/secrets.example.json config/secrets.json   # put your Unsplash access key here
flutter run --dart-define-from-file=config/app.env --dart-define-from-file=config/secrets.json
```

- `config/app.env` holds public settings and is committed.
- `config/secrets.json` holds the key and is git-ignored.
- Without them the app fails fast at startup and tells you which files to pass.

## Project structure

```
lib/
├── main.dart                         Opens storage and runs the app inside a ProviderScope
├── core/
│   ├── config/app_config.dart        Build-time settings and their provider
│   ├── design/                       ThemeExtension color tokens, AppTheme, and 2-pane AppAdaptive
│   └── network/dio_client.dart       One DioClient provider per server (Unsplash)
├── di/
│   └── usecase_providers.dart        Use case providers
├── domain/
│   ├── entities/                     PhotoEntity, FavoritePhoto, PhotoFailure, ThemePreference
│   ├── repositories/                 PhotoRepository, FavoriteRepository, SettingsRepository
│   └── usecases/                     PhotoUseCase, FavoriteUseCase, SettingsUseCase
├── data/
│   ├── datasources/                  PhotoRemoteDataSource (Retrofit), AppDatabase (Drift)
│   ├── models/                       PhotoModel (Freezed) with toEntity()
│   └── repositories/                 Repository implementations and their providers
├── presentation/
│   ├── common/                       runMutation helper, PhotoCard, ThemePreference -> ThemeMode mapper
│   ├── home/view/                    Tab container
│   ├── photo/                        Photo list (with 2-pane layout), PhotoDetailScreen (`/photos/:id`), ViewModels
│   ├── favorite/                     Drift-backed reactive favorites list + Mutation actions
│   ├── settings/                     StorageService-backed ThemeViewModel
│   └── router/app_router.dart        go_router configuration and route constants
└── l10n/                             ARB files (en, ja, ko); Korean is the template
```

Dependencies point inward: `presentation → domain ← data`, and `core` imports none of them. This rule is enforced automatically by `test/architecture_test.dart`.

## Key patterns demonstrated

- **Remote API (`Retrofit` + `DioClient`)**: `PhotoRemoteDataSource` fetches paged lists (`GET /photos`) and individual photos (`GET /photos/{id}`), mapping `DioException` / `Failure` into domain `PhotoFailure`.
- **Local database (`Drift` + `Stream` + `clock`)**: `FavoriteRepositoryImpl` stores favorites in SQLite (`AppDatabase`), records deterministic `clock.now()` timestamps, and streams live updates to `FavoriteViewModel`.
- **User actions (`Riverpod Mutation`)**: `toggleFavoriteMutation(photoId)` and `removeFavoriteMutation(photoId)` run through `runMutation(...)` to guard duplicate taps while `isPending` and surface errors via `ref.listen` snack bars.
- **Key-value settings (`StorageService`)**: `SettingsRepositoryImpl` persists the appearance preference (`system` / `light` / `dark`) and binds it to `MaterialApp.router` via `ThemeViewModel`.
- **Navigation (`go_router`)**: `appRouterProvider` is a single `keepAlive` provider with no `ref.watch`, `StatefulShellRoute.indexedStack` tabs, and a `/photos/:id` sub-route taking only `photoId` so deep links work identically to in-app navigation.
- **Design tokens & responsive layout (`ThemeExtension` + `AppAdaptive`)**: Semantic `AppColors` tokens power light/dark themes, and `PhotoScreen` switches to a split two-pane view on screens `>= 600×600` (with foldable hinge awareness).

## Tests & CI

```bash
flutter analyze
flutter test
```

- `test/architecture_test.dart` enforces layer import rules, router `ref.watch` prohibition, and `snake_case` filenames.
- `test/favorite_test.dart` tests real in-memory Drift (`NativeDatabase.memory()`) with `withClock(...)`, Riverpod `Mutation` concurrency/error handling, and `FavoriteScreen`.
- `test/photo_test.dart` covers `PhotoRepositoryImpl` (list + single photo + failure mapping), `PhotoViewModel`, retry UI, `/photos/:id` deep-link detail, and two-pane adaptive layout.
- `test/settings_test.dart` verifies `StorageService`-backed `SettingsRepositoryImpl` and `ThemeViewModel`.
- `test/home_test.dart` pumps the full app and verifies tab switching, theme toggling, cross-tab favorite sync, and navigation to detail.
- `.github/workflows/ci.yml` runs code generation, `flutter analyze`, and `flutter test` on every PR and push to `main`.

## Code generation

```bash
flutter gen-l10n
dart run build_runner build    # or: dart run build_runner watch
```

Generated files (`*.g.dart`, `*.freezed.dart`, `app_localizations*.dart`) are git-ignored, so run the generators after cloning.

## Claude Code skills

`.claude/skills/` includes project-aligned skills: `add-feature`, `add-api`, `add-model`, and `review-arch`.

## History

Started as the example app in [leaf-flutter-architecture](https://github.com/Im-Tae/leaf-flutter-architecture). The foundation package now lives in [leaf-architecture](https://github.com/leafworks-team/leaf-architecture) and this app consumes it as a git dependency.
