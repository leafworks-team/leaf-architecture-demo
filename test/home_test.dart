import 'package:architecture_sample/data/repositories/favorite_repository_impl.dart';
import 'package:architecture_sample/data/repositories/photo_repository_impl.dart';
import 'package:architecture_sample/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_architecture/leaf_architecture.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('tabs switch cleanly, favorite syncs across tabs, and theme toggle persists', (tester) async {
    final photos = FakePhotoRepository()..pages[1] = [testPhoto('a', description: 'Sunset cliff')];
    final favorites = MemoryFavoriteRepository();
    final storage = MemoryStorageService();
    addTearDown(favorites.dispose);

    // Keep single-pane mobile dimensions so tapping a photo pushes `/photos/:id`.
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoRepositoryProvider.overrideWithValue(photos),
          favoriteRepositoryProvider.overrideWithValue(favorites),
          storageServiceProvider.overrideWithValue(storage),
        ],
        child: const ArchitectureSampleApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Toggle theme from system -> light.
    await tester.tap(find.byKey(const ValueKey('theme-toggle-button')));
    await tester.pumpAndSettle();
    expect(storage.read<String>('theme_preference'), 'light');

    // Favorite photo 'a' from the photo grid and verify it appears in the Favorite tab.
    await tester.tap(find.byKey(const ValueKey('favorite-toggle-a')));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.favorite).last);
    await tester.pumpAndSettle();
    expect(find.text('Sunset cliff'), findsOneWidget);

    // Tapping a favorite opens `/photos/a` detail route.
    await tester.tap(find.text('Sunset cliff'));
    await tester.pumpAndSettle();
    expect(find.text('Photo Detail'), findsOneWidget);
    expect(find.text('Sunset cliff'), findsOneWidget);
  });
}
