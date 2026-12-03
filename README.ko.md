# Leaf Architecture Demo

[leaf-architecture](https://github.com/leafworks-team/leaf-architecture) 기반 Flutter 앱의 레퍼런스 구현입니다. Clean Architecture 레이어 분리, Riverpod 기반 MVVM, Riverpod 단일 DI, Retrofit 네트워크, Drift 로컬 SQLite 저장소, Riverpod `Mutation` 액션, `go_router` 딥링크 라우팅, `ThemeExtension` 디자인 토큰, 반응형 2-pane 레이아웃을 하나의 앱으로 보여 줍니다. 사진 데이터는 [Unsplash API](https://unsplash.com/developers)를 사용합니다.

[English](README.md) · **한국어**

이 앱이 따르는 설계 규칙은 [아키텍처 가이드](https://github.com/leafworks-team/leaf-architecture/blob/main/ARCHITECTURE.ko.md)에 정리되어 있습니다.

## 요구 사항

- Flutter 3.47.5 이상 (Dart 3.13.4)
- Unsplash Access Key ([앱 생성](https://unsplash.com/oauth/applications))

## 시작하기

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build

cp config/secrets.example.json config/secrets.json   # Unsplash access key 입력
flutter run --dart-define-from-file=config/app.env --dart-define-from-file=config/secrets.json
```

- `config/app.env`에는 공개 설정만 담으며 저장소에 커밋합니다.
- `config/secrets.json`에는 API 키를 담으며 `.gitignore`로 제외합니다.
- 필수 설정 없이 실행하면 앱 시작 시 즉시 실패(fail-fast)하며 필요한 파일을 안내합니다.

## 프로젝트 구조

```
lib/
├── main.dart                         StorageService 초기화 후 ProviderScope로 앱 실행
├── core/
│   ├── config/app_config.dart        빌드 시 주입하는 환경 설정과 Provider
│   ├── design/                       ThemeExtension 컬러 토큰, AppTheme, 2-pane AppAdaptive
│   └── network/dio_client.dart       서버별 DioClient Provider (Unsplash)
├── di/
│   └── usecase_providers.dart        유스케이스 Provider
├── domain/
│   ├── entities/                     PhotoEntity, FavoritePhoto, PhotoFailure, ThemePreference
│   ├── repositories/                 PhotoRepository, FavoriteRepository, SettingsRepository
│   └── usecases/                     PhotoUseCase, FavoriteUseCase, SettingsUseCase
├── data/
│   ├── datasources/                  PhotoRemoteDataSource (Retrofit), AppDatabase (Drift)
│   ├── models/                       toEntity()를 포함한 PhotoModel (Freezed)
│   └── repositories/                 Repository 구현체와 Provider
├── presentation/
│   ├── common/                       runMutation 헬퍼, PhotoCard, ThemePreference → ThemeMode 매퍼
│   ├── home/view/                    하단 탭 컨테이너
│   ├── photo/                        사진 목록(2-pane 반응형), PhotoDetailScreen(`/photos/:id`), ViewModel
│   ├── favorite/                     Drift 기반 실시간 즐겨찾기 목록 + Mutation 액션
│   ├── settings/                     StorageService 기반 ThemeViewModel
│   └── router/app_router.dart        go_router 설정과 경로 상수
└── l10n/                             다국어 ARB 파일 (ko 템플릿, en, ja)
```

의존 방향은 안쪽(`presentation → domain ← data`)으로만 향하며, `core`는 앱 레이어를 import하지 않습니다. 이 규칙은 `test/architecture_test.dart`로 자동 검증됩니다.

## 주요 적용 패턴

- **원격 API (`Retrofit` + `DioClient`)**: `PhotoRemoteDataSource`로 목록(`GET /photos`)과 단건(`GET /photos/{id}`)을 조회하고, 전송 에러를 도메인 `PhotoFailure`로 변환합니다.
- **로컬 DB (`Drift` + `Stream` + `clock`)**: `FavoriteRepositoryImpl`이 SQLite(`AppDatabase`)에 즐겨찾기를 저장하고 `clock.now()`로 저장 시각을 기록하며, `FavoriteViewModel`이 `Stream`으로 변경 사항을 실시간 구독합니다.
- **사용자 액션 (`Riverpod Mutation`)**: `toggleFavoriteMutation(photoId)`, `removeFavoriteMutation(photoId)`를 `runMutation(...)`으로 감싸 실행 중(`isPending`) 중복 탭을 방지하고 실패 시 스낵바로 안내합니다.
- **키-값 설정 (`StorageService`)**: `SettingsRepositoryImpl`이 테마 설정(`system` / `light` / `dark`)을 영구 저장하고 `ThemeViewModel`을 통해 `MaterialApp.router`에 반영합니다.
- **라우팅 (`go_router`)**: `appRouterProvider`는 `ref.watch` 없는 단일 `keepAlive` Provider로 유지하며, `StatefulShellRoute.indexedStack` 탭과 `photoId`만 받는 `/photos/:id` 하위 경로를 제공합니다.
- **디자인 토큰 · 반응형 (`ThemeExtension` + `AppAdaptive`)**: 시맨틱 `AppColors` 토큰으로 라이트/다크 테마를 구성하고, `600×600` 이상 화면(태블릿·폴더블)에서는 목록+상세 2-pane 레이아웃으로 자동 전환합니다.

## 테스트 및 CI

```bash
flutter analyze
flutter test
```

- `test/architecture_test.dart`: 레이어 import 규칙, 라우터 `ref.watch` 금지, `snake_case` 파일명 자동 검사.
- `test/favorite_test.dart`: 인메모리 Drift(`NativeDatabase.memory()`) + `withClock(...)` 시간 고정 테스트, `Mutation` 중복/오류 제어, `FavoriteScreen` 위젯 테스트.
- `test/photo_test.dart`: `PhotoRepositoryImpl`(목록·단건·오류 변환), `PhotoViewModel`, 재시도 UI, `/photos/:id` 딥링크 상세, 2-pane 반응형 레이아웃 테스트.
- `test/settings_test.dart`: `StorageService` 기반 `SettingsRepositoryImpl` 및 `ThemeViewModel` 테스트.
- `test/home_test.dart`: 전체 앱 통합 테스트(탭 전환, 테마 토글, 즐겨찾기 탭 동기화, 상세 이동).
- `.github/workflows/ci.yml`: PR 및 `main` 푸시마다 코드 생성, `flutter analyze`, `flutter test`를 자동 실행합니다.

## 코드 생성

```bash
flutter gen-l10n
dart run build_runner build    # 또는: dart run build_runner watch
```

생성 파일(`*.g.dart`, `*.freezed.dart`, `app_localizations*.dart`)은 `.gitignore`에 포함되어 있으므로 클론 후 생성기를 실행해야 합니다.

## Claude Code 스킬

`.claude/skills/`에 프로젝트 규칙을 따르는 스킬(`add-feature`, `add-api`, `add-model`, `review-arch`)이 포함되어 있습니다.

## 연혁

[leaf-flutter-architecture](https://github.com/Im-Tae/leaf-flutter-architecture)의 예제 앱에서 시작했습니다. 기반 패키지는 [leaf-architecture](https://github.com/leafworks-team/leaf-architecture)로 분리되었으며 이 앱은 git 의존성으로 참조합니다.
