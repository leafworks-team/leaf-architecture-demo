---
name: review-arch
description: 현재 코드가 Clean Architecture 규칙과 프로젝트 컨벤션을 준수하는지 검사한다. 위반 사항을 찾아 보고한다.
allowed-tools: Read, Glob, Grep
---

# 아키텍처 리뷰

전체 프로젝트를 검사하여 Clean Architecture 규칙과 프로젝트 컨벤션 위반을 찾는다.
(`test/architecture_test.dart`가 핵심 import·라우터·파일명 규칙을 자동 검증하므로 테스트 실행 결과도 함께 확인한다.)

## 검사 항목

### 1. 의존성 방향 위반

- `lib/domain/` 전체 → Flutter · Dio · Drift · `leaf_architecture` · `data` · `presentation` · `di` import 금지 (예외: 순수 Dart인 `lib/core/utils/`)
- `lib/domain/repositories/` → 추상 클래스만 존재해야 함
- `lib/domain/usecases/` → Provider 금지 (`lib/di/usecase_providers.dart`에 등록)
- `lib/core/` → `domain` · `data` · `presentation` · `di` import 금지. 도메인 타입이 필요한 위젯·매핑은 `lib/presentation/common/`에 배치

### 2. Provider 위치 및 DI

- Repository Provider → `data/repositories/` 구현체와 같은 파일에 배치
- ViewModel Provider → `presentation/{feature}/viewmodels/`에 `@riverpod`으로 정의
- 수동 `Provider()`, `StateNotifierProvider()`, `NotifierProvider()` 사용 금지 (`@riverpod` 필수)
- GetIt 같은 서비스 로케이터(`getIt<T>()`) 금지
- 비동기 초기화 인프라(`StorageService` 등)는 `main`에서 열어 `ProviderScope(overrides: ...)`로 주입

### 3. 파일명 컨벤션

- `lib/` 아래 모든 `.dart` 파일은 `snake_case`여야 함

### 4. Freezed 모델 규칙

- `lib/data/models/`의 모델은 `@freezed sealed class`
- `part '*.freezed.dart'` + `part '*.g.dart'` 선언 포함
- `domain`으로 전달되는 모델에는 `toEntity()` 확장 메서드 구현

### 5. DataSource 및 저장소 규칙

- 원격 DataSource는 `@RestApi()` Retrofit 인터페이스 (`dio.get()` 직접 호출 금지)
- `package:leaf_architecture/network.dart`는 원격 DataSource/Repository 파일에서만 import (`presentation/`에서 import 금지)
- CRUD·조회가 필요한 사용자 데이터는 Drift(`AppDatabase`), 단순 키-값 설정은 `StorageService` 사용
- 시간 의존 로직은 `DateTime.now()` 대신 `clock.now()` 사용

### 6. 라우팅

- 라우터는 `lib/presentation/router/app_router.dart`의 단일 `@Riverpod(keepAlive: true)` Provider이며 `ref.onDispose(router.dispose)` 호출
- `appRouter` Provider 내부에서 `ref.watch` 금지 (`redirect`에서는 `ref.read`)
- 경로는 `Routes` 상수만 사용, 딥링크 가능 화면은 경로 파라미터의 `id`만 받음
- 탭은 `StatefulShellRoute.indexedStack`, 다이얼로그·바텀시트는 `showDialog`·`showModalBottomSheet` 사용

### 7. Mutation 규칙

- 실패 피드백 또는 항목별 진행 상태(`isPending`)가 필요한 사용자 동작은 `Mutation`과 `runMutation()`으로 감쌈
- `Mutation`은 ViewModel 파일 최상위에 선언하고, `run`은 ViewModel 메서드에서 호출하며, View는 `isPending` 동안 버튼을 비활성화하고 `hasError`를 `ref.listen`으로 표시

### 8. 정적 분석 및 테스트

`flutter analyze` 경고 0건 및 `flutter test`(아키텍처 가드 포함) 전체 통과 확인.

## 출력 형식

```
## 아키텍처 리뷰 결과

### 위반 사항
- [ ] {파일 경로}: {위반 내용} ({검사 항목 번호})

### 통과
- [x] 의존성 방향
- [x] Provider 위치 및 DI
...
```

위반이 없으면 "모든 검사 항목을 통과했습니다."로 보고한다.
