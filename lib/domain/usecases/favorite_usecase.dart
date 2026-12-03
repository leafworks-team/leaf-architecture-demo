import '../entities/favorite_photo.dart';
import '../entities/photo_entity.dart';
import '../repositories/favorite_repository.dart';

class FavoriteUseCase {
  const FavoriteUseCase(this._repository);

  final FavoriteRepository _repository;

  Stream<List<FavoritePhoto>> watchFavorites() => _repository.watchFavorites();

  Future<bool> toggleFavorite(PhotoEntity photo) => _repository.toggleFavorite(photo);

  Future<void> removeFavorite(String photoId) => _repository.removeFavorite(photoId);
}
