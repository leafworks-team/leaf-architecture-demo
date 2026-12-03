---
name: add-feature
description: Clean Architecture 구조에 맞게 새 기능을 추가한다. 기능명을 인자로 받아 Entity, Repository, Model, DataSource, UseCase, ViewModel, Screen을 순서대로 생성한다.
argument-hint: [feature-name]
allowed-tools: Read, Write, Edit, Glob, Grep, Bash
---

# 새 기능 추가

`$ARGUMENTS` 기능을 Clean Architecture 구조에 맞게 생성한다.

## 생성 순서 및 규칙

### 1. Domain 레이어 (외부 의존성 없음)

**Entity** (`lib/domain/entities/$ARGUMENTS_entity.dart`)
- 순수 Dart 클래스
- 외부 패키지 import 금지 (Flutter, Dio, Drift, `leaf_architecture` 등 금지)

**Repository 인터페이스** (`lib/domain/repositories/$ARGUMENTS_repository.dart`)
- `abstract class`만 정의
- `data` 레이어 import 금지
- Provider 연결 코드 금지

**UseCase** (`lib/domain/usecases/$ARGUMENTS_usecase.dart`)
- 순수 Dart 클래스. 추상 Repository를 생성자로 주입받음
- Provider는 `lib/di/usecase_providers.dart`에 `@riverpod`으로 등록 (`domain`이 `data`를 import하지 않도록 분리)

**Failure** (`lib/domain/entities/$ARGUMENTS_failure.dart`, 필요 시)
- 실패 종류 `enum` + `Exception` 구현 클래스. 화면이 네트워크 라이브러리를 몰라도 오류 문구를 선택할 수 있도록 구성

**저장소 없이 계산만 하는 규칙**은 `lib/domain/services/`에 순수 함수·클래스로 두고 유스케이스로 감싸지 않는다.

### 2. Data 레이어

**Model** (`lib/data/models/$ARGUMENTS_model.dart`)
- `@freezed sealed class`
- `part '$ARGUMENTS_model.freezed.dart'` + `part '$ARGUMENTS_model.g.dart'`
- `fromJson` 팩토리 메서드
- `toEntity()` 확장 메서드로 Entity 변환

**DataSource** (`lib/data/datasources/`)
- 원격: `@RestApi()` Retrofit 인터페이스 (`$ARGUMENTS_remote_data_source.dart`). `package:leaf_architecture/network.dart`만 import
- 로컬 DB: CRUD·구독이 필요한 사용자 데이터는 Drift(`AppDatabase`) 테이블로 정의
- 키-값 설정: 단순 설정·플래그는 `StorageService`(`storageServiceProvider`) 사용
- 현재 시각이 필요하면 `DateTime.now()` 대신 `package:clock/clock.dart`의 `clock.now()`를 사용해 테스트에서 시간을 고정할 수 있게 한다

**Repository 구현체** (`lib/data/repositories/$ARGUMENTS_repository_impl.dart`)
- Domain 추상 Repository를 `implements`
- `@riverpod` Provider를 구현체와 같은 파일에 배치
- `part '$ARGUMENTS_repository_impl.g.dart'`
- `DioException`을 잡아 domain Failure로 변환 (`error.error`가 `leaf_architecture`의 `Failure`)

### 3. Presentation 레이어

**State** (`lib/presentation/$ARGUMENTS/state/$ARGUMENTS_state.dart`)
- Status enum 정의 (`initial`, `loading`, `loaded`, `failure` 등)
- `@freezed sealed class` + `part '$ARGUMENTS_state.freezed.dart'`
- 목록이 크면 `@Freezed(equal: false)`

**ViewModel** (`lib/presentation/$ARGUMENTS/viewmodels/$ARGUMENTS_viewmodel.dart`)
- `@riverpod class` + `extends _$ClassName`
- `part '$ARGUMENTS_viewmodel.g.dart'`
- `build()`는 초기 상태(또는 로컬 DB `Stream`)만 반환. UseCase는 메서드 안에서 `ref.read(...UseCaseProvider)`로 조회
- `await` 뒤에는 `if (ref.mounted)` 확인 후 상태 갱신
- **실패 피드백 또는 항목별 실행 상태(`isPending`)가 필요한 사용자 액션**은 파일 최상위 `Mutation<T>()`과 `lib/presentation/common/mutations.dart`의 `runMutation()`으로 감싼다

**Screen** (`lib/presentation/$ARGUMENTS/view/$ARGUMENTS_screen.dart`)
- `ConsumerWidget` 또는 `ConsumerStatefulWidget`
- 색상은 `core/design/tokens.dart`의 `context.appColors` 토큰을 사용하고, 도메인 타입과 UI 타입의 매핑은 `lib/presentation/common/`에 둔다
- 경로 문자열을 직접 쓰지 않고 `Routes` 상수(`context.go(Routes.$ARGUMENTS)`)로 이동
- 다이얼로그·스낵바 같은 일회성 이벤트는 `ref.listen`으로 처리
- 다이얼로그·바텀시트는 라우트로 등록하지 않고 `showDialog`·`showModalBottomSheet`로 표시

### 4. 다국어 처리

ARB 파일 3개에 문자열 추가:
- `lib/l10n/app_ko.arb` (한국어 템플릿)
- `lib/l10n/app_en.arb` (영어)
- `lib/l10n/app_ja.arb` (일본어)

**키 네이밍 규칙**: `{screen명}_{위치}_{설명}` (`snake_case`)
- 하드코딩된 사용자 노출 문자열 금지

### 5. 라우팅

라우터는 `lib/presentation/router/app_router.dart` 하나에서 관리한다 (`go_router`).

- `Routes`에 경로 상수(또는 `id` 빌더 메서드) 추가
- 딥링크·경로로 직접 진입 가능한 화면은 경로 파라미터 `id`만 전달받고 상세 데이터는 Provider에서 조회
- `appRouter` Provider 내부에서 `ref.watch` 금지 (`redirect`에서는 `ref.read` 사용)

### 6. 코드 생성 및 검증

```bash
flutter gen-l10n
dart run build_runner build
flutter analyze
flutter test
```

## 컨벤션

- 파일명: `snake_case.dart`
- Provider: `@riverpod`으로 자동 생성 (수동 Provider 작성 금지)
- 테스트 Fake: `test/support/`에 재사용 가능하게 배치하고, `test/architecture_test.dart`가 통과하는지 확인
