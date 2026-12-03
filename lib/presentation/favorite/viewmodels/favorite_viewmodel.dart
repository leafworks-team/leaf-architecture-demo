import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../di/usecase_providers.dart';
import '../../../domain/entities/favorite_photo.dart';
import '../../../domain/entities/photo_entity.dart';
import '../../common/mutations.dart';

part 'favorite_viewmodel.g.dart';

/// Keyed by photo ID so each card tracks its own pending/error state independently.
final toggleFavoriteMutation = Mutation<bool>();

/// Keyed by photo ID for explicit removals from the favorites tab.
final removeFavoriteMutation = Mutation<void>();

/// Reactive favorite photo list backed by Drift.
@Riverpod(keepAlive: true)
class FavoriteViewModel extends _$FavoriteViewModel {
  @override
  Stream<List<FavoritePhoto>> build() => ref.watch(favoriteUseCaseProvider).watchFavorites();

  Future<void> toggle(PhotoEntity photo) => runMutation(
    ref,
    toggleFavoriteMutation(photo.id),
    (tsx) => tsx.get(favoriteUseCaseProvider).toggleFavorite(photo),
  );

  Future<void> remove(String photoId) => runMutation(
    ref,
    removeFavoriteMutation(photoId),
    (tsx) => tsx.get(favoriteUseCaseProvider).removeFavorite(photoId),
  );
}
