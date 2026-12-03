import '../entities/photo_entity.dart';
import '../repositories/photo_repository.dart';

class PhotoUseCase {
  const PhotoUseCase(this.repository);

  final PhotoRepository repository;

  Future<List<PhotoEntity>> getPhotos(int page, int perPage) => repository.getPhotos(page, perPage);

  Future<PhotoEntity> getPhoto(String id) => repository.getPhoto(id);
}
