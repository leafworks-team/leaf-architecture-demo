import 'dart:async';

import 'package:architecture_sample/core/design/theme.dart';
import 'package:architecture_sample/data/datasources/app_database.dart';
import 'package:architecture_sample/data/repositories/favorite_repository_impl.dart';
import 'package:architecture_sample/domain/entities/favorite_photo.dart';
import 'package:architecture_sample/l10n/app_localizations.dart';
import 'package:architecture_sample/presentation/favorite/view/favorite_screen.dart';
import 'package:architecture_sample/presentation/favorite/viewmodels/favorite_viewmodel.dart';
import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  group('FavoriteRepositoryImpl (Drift)', () {
    late AppDatabase db;
    late FavoriteRepositoryImpl repository;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repository = FavoriteRepositoryImpl(db);
    });

    tearDown(() => db.close());

    test('persists favorites with deterministic clock timestamps and emits newest first', () async {
      final t1 = DateTime.utc(2026, 12, 3, 9, 0);
      final t2 = DateTime.utc(2026, 12, 3, 10, 30);

      final addedFirst = await withClock(
        Clock.fixed(t1),
        () => repository.toggleFavorite(testPhoto('a', description: 'First')),
      );
      final addedSecond = await withClock(
        Clock.fixed(t2),
        () => repository.toggleFavorite(testPhoto('b', description: 'Second')),
      );

      expect(addedFirst, isTrue);
      expect(addedSecond, isTrue);

      final list = await repository.watchFavorites().first;
      expect(list.map((item) => item.photo.id), ['b', 'a']);
      expect(list.first.savedAt, t2);
      expect(list.last.savedAt, t1);
    });

    test('toggling an existing favorite removes it and updates the stream', () async {
      final emitted = <List<String>>[];
      final sub = repository.watchFavorites().listen((items) => emitted.add(items.map((e) => e.photo.id).toList()));
      addTearDown(sub.cancel);

      await repository.toggleFavorite(testPhoto('a'));
      final removed = await repository.toggleFavorite(testPhoto('a'));
      expect(removed, isFalse);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(emitted.last, isEmpty);
    });
  });

  group('FavoriteViewModel & Mutation', () {
    test('ignores duplicate concurrent toggle calls while pending', () async {
      final repo = MemoryFavoriteRepository();
      final gate = Completer<void>();
      repo.gate = gate;
      addTearDown(repo.dispose);

      final container = ProviderContainer(overrides: [favoriteRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(container.dispose);

      final photo = testPhoto('dup');
      final mutation = toggleFavoriteMutation(photo.id);
      container.listen(mutation, (_, _) {});

      final first = container.read(favoriteViewModelProvider.notifier).toggle(photo);
      expect(container.read(mutation).isPending, isTrue);

      final second = container.read(favoriteViewModelProvider.notifier).toggle(photo);
      gate.complete();
      await Future.wait([first, second]);

      expect(repo.toggleCalls, 1);
      expect(container.read(mutation).isPending, isFalse);
    });

    test('exposes failure through Mutation state instead of throwing', () async {
      final repo = MemoryFavoriteRepository()..nextError = StateError('disk full');
      addTearDown(repo.dispose);

      final container = ProviderContainer(overrides: [favoriteRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(container.dispose);

      final photo = testPhoto('fail');
      final mutation = toggleFavoriteMutation(photo.id);
      container.listen(mutation, (_, _) {});

      await container.read(favoriteViewModelProvider.notifier).toggle(photo);
      expect(container.read(mutation).hasError, isTrue);
    });
  });

  group('FavoriteScreen', () {
    testWidgets('shows saved photos, removes one, and displays error snack bar on failure', (tester) async {
      final savedAt = DateTime.utc(2026, 12, 3, 12, 0);
      final repo = MemoryFavoriteRepository([
        FavoritePhoto(
          photo: testPhoto('a', description: 'Mountain sunrise'),
          savedAt: savedAt,
        ),
        FavoritePhoto(
          photo: testPhoto('b', description: 'Ocean wave'),
          savedAt: savedAt,
        ),
      ]);
      addTearDown(repo.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [favoriteRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const FavoriteScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mountain sunrise'), findsOneWidget);
      expect(find.text('Ocean wave'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('favorite-remove-a')));
      await tester.pumpAndSettle();
      expect(find.text('Mountain sunrise'), findsNothing);
      expect(find.text('Ocean wave'), findsOneWidget);

      repo.nextError = StateError('io error');
      await tester.tap(find.byKey(const ValueKey('favorite-remove-b')));
      await tester.pumpAndSettle();
      expect(find.text('Could not update favorite'), findsOneWidget);
    });
  });
}
