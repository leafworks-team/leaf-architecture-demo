import 'package:architecture_sample/core/config/app_config.dart';
import 'package:architecture_sample/core/design/theme.dart';
import 'package:architecture_sample/core/network/dio_client.dart';
import 'package:architecture_sample/data/repositories/favorite_repository_impl.dart';
import 'package:architecture_sample/data/repositories/photo_repository_impl.dart';
import 'package:architecture_sample/domain/entities/photo_entity.dart';
import 'package:architecture_sample/domain/entities/photo_failure.dart';
import 'package:architecture_sample/l10n/app_localizations.dart';
import 'package:architecture_sample/presentation/photo/state/photo_state.dart';
import 'package:architecture_sample/presentation/photo/view/photo_detail_screen.dart';
import 'package:architecture_sample/presentation/photo/view/photo_screen.dart';
import 'package:architecture_sample/presentation/photo/viewmodels/photo_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_architecture/leaf_architecture.dart';

import 'support/fakes.dart';

void main() {
  group('PhotoRepositoryImpl', () {
    ProviderContainer containerFor(FakeServer server) {
      final container = ProviderContainer(overrides: [appConfigProvider.overrideWithValue(testAppConfig)]);
      addTearDown(container.dispose);
      container.read(unsplashDioClientProvider).dio.httpClientAdapter = server;
      return container;
    }

    test('maps the response to entities and sends the access key', () async {
      final server = FakeServer(200, [photoJson('a'), photoJson('b')]);
      final photos = await containerFor(server).read(photoRepositoryProvider).getPhotos(1, 20);
      expect(photos.map((photo) => photo.id), ['a', 'b']);
      expect(photos.first.thumbUrl, 'https://img.test/a/t');
      expect(server.requests.single.headers['Authorization'], 'Client-ID test-key');
      expect(server.requests.single.uri.queryParameters, {'page': '1', 'per_page': '20'});
    });

    test('fetches a single photo by id for deep links', () async {
      final server = FakeServer(200, photoJson('deep-1', description: 'Forest trail'));
      final photo = await containerFor(server).read(photoRepositoryProvider).getPhoto('deep-1');
      expect(photo.id, 'deep-1');
      expect(photo.description, 'Forest trail');
      expect(server.requests.single.uri.path, '/photos/deep-1');
    });

    test('turns transport errors into PhotoFailure', () async {
      Future<PhotoFailureKind?> kindFor(FakeServer server) async {
        try {
          await containerFor(server).read(photoRepositoryProvider).getPhotos(1, 20);
        } on PhotoFailure catch (failure) {
          return failure.kind;
        }
        return null;
      }

      expect(
        await kindFor(
          FakeServer(500, {
            'errors': ['oops'],
          }),
        ),
        PhotoFailureKind.server,
      );
      expect(await kindFor(FakeServer(null)), PhotoFailureKind.network);
    });
  });

  group('PhotoViewModel', () {
    late FakePhotoRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = FakePhotoRepository();
      container = ProviderContainer(overrides: [photoRepositoryProvider.overrideWithValue(repository)]);
      addTearDown(container.dispose);
      container.listen(photoViewModelProvider, (_, _) {}); // keeps the auto-dispose provider alive
    });

    PhotoState read() => container.read(photoViewModelProvider);
    PhotoViewModel viewModel() => container.read(photoViewModelProvider.notifier);

    test('loads the first page, then appends the next one', () async {
      repository.pages[1] = [testPhoto('a'), testPhoto('b')];
      repository.pages[2] = [testPhoto('c')];
      await viewModel().fetchPhotos();
      expect(read().status, PhotoStatus.loaded);
      await viewModel().fetchMorePhotos();
      expect(read().photos.map((photo) => photo.id), ['a', 'b', 'c']);
      expect(read().page, 2);
    });

    test('a failed first page shows the failure', () async {
      repository.pages[1] = const PhotoFailure(PhotoFailureKind.network);
      await viewModel().fetchPhotos();
      expect(read().status, PhotoStatus.failure);
      expect(read().failure, PhotoFailureKind.network);
    });

    test('a failed next page keeps the photos already shown', () async {
      repository.pages[1] = [testPhoto('a')];
      repository.pages[2] = const PhotoFailure(PhotoFailureKind.server);
      await viewModel().fetchPhotos();
      await viewModel().fetchMorePhotos();
      expect(read().status, PhotoStatus.loaded);
      expect(read().photos.map((photo) => photo.id), ['a']);
      expect(read().failure, PhotoFailureKind.server);
    });
  });

  group('PhotoScreen & PhotoDetailScreen', () {
    testWidgets('PhotoScreen offers a retry when the first page fails', (tester) async {
      final repository = FakePhotoRepository()..pages[1] = const PhotoFailure(PhotoFailureKind.network);
      final favorites = MemoryFavoriteRepository();
      addTearDown(favorites.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            photoRepositoryProvider.overrideWithValue(repository),
            favoriteRepositoryProvider.overrideWithValue(favorites),
            storageServiceProvider.overrideWithValue(MemoryStorageService()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const PhotoScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Check your internet connection'), findsOneWidget);

      repository.pages[1] = <PhotoEntity>[];
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('No photos'), findsOneWidget);
    });

    testWidgets('PhotoScreen switches to two-pane layout on wide screens', (tester) async {
      final repository = FakePhotoRepository()..pages[1] = [testPhoto('p1', description: 'Alpine lake')];
      final favorites = MemoryFavoriteRepository();
      addTearDown(favorites.dispose);

      tester.view.physicalSize = const Size(900, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            photoRepositoryProvider.overrideWithValue(repository),
            favoriteRepositoryProvider.overrideWithValue(favorites),
            storageServiceProvider.overrideWithValue(MemoryStorageService()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const PhotoScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Select a photo to view details'), findsOneWidget);

      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();
      expect(find.text('Alpine lake'), findsOneWidget);
    });

    testWidgets('PhotoDetailScreen loads a photo by id and toggles favorite', (tester) async {
      final repository = FakePhotoRepository()..byId['solo'] = testPhoto('solo', description: 'Deep-linked photo');
      final favorites = MemoryFavoriteRepository();
      addTearDown(favorites.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            photoRepositoryProvider.overrideWithValue(repository),
            favoriteRepositoryProvider.overrideWithValue(favorites),
            storageServiceProvider.overrideWithValue(MemoryStorageService()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const PhotoDetailScreen(photoId: 'solo'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Deep-linked photo'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('detail-favorite-toggle-solo')));
      await tester.pumpAndSettle();
      expect(favorites.current.map((item) => item.photo.id), ['solo']);
    });
  });
}
