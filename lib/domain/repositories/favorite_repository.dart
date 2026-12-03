import '../entities/favorite_photo.dart';
import '../entities/photo_entity.dart';

abstract class FavoriteRepository {
  Stream<List<FavoritePhoto>> watchFavorites();

  /// Adds [photo] if not yet saved, otherwise removes it. Returns `true` when added, `false` when removed.
  Future<bool> toggleFavorite(PhotoEntity photo);

  Future<void> removeFavorite(String photoId);
}
