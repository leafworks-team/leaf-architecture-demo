import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../di/usecase_providers.dart';
import '../../../domain/entities/photo_entity.dart';
import '../../favorite/viewmodels/favorite_viewmodel.dart';
import 'photo_viewmodel.dart';

part 'photo_detail_viewmodel.g.dart';

/// Resolves a photo by [photoId] for both in-app navigation and deep links (`/photos/:id`).
///
/// Checks photos already in memory (photo list or favorites) first to avoid redundant network calls, and falls back
/// to the remote API when opened directly from a link.
@riverpod
Future<PhotoEntity> photoDetail(Ref ref, String photoId) async {
  for (final photo in ref.read(photoViewModelProvider).photos) {
    if (photo.id == photoId) return photo;
  }
  final favorites = ref.read(favoriteViewModelProvider).asData?.value ?? const [];
  for (final item in favorites) {
    if (item.photo.id == photoId) return item.photo;
  }
  return ref.read(photoUseCaseProvider).getPhoto(photoId);
}
