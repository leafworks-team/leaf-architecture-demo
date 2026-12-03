import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/favorite_photo.dart';
import '../../domain/entities/photo_entity.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/app_database.dart';

part 'favorite_repository_impl.g.dart';

@Riverpod(keepAlive: true)
FavoriteRepository favoriteRepository(Ref ref) => FavoriteRepositoryImpl(ref.watch(appDatabaseProvider));

class FavoriteRepositoryImpl implements FavoriteRepository {
  FavoriteRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<FavoritePhoto>> watchFavorites() {
    final query = _db.select(_db.favoritePhotos)
      ..orderBy([(row) => OrderingTerm(expression: row.savedAt, mode: OrderingMode.desc)]);
    return query.watch().map((rows) => rows.map(_toEntity).toList());
  }

  @override
  Future<bool> toggleFavorite(PhotoEntity photo) => _db.transaction(() async {
    final existing = await (_db.select(_db.favoritePhotos)..where((row) => row.id.equals(photo.id))).getSingleOrNull();
    if (existing != null) {
      await (_db.delete(_db.favoritePhotos)..where((row) => row.id.equals(photo.id))).go();
      return false;
    }
    await _db
        .into(_db.favoritePhotos)
        .insert(
          FavoritePhotosCompanion.insert(
            id: photo.id,
            url: photo.url,
            thumbUrl: photo.thumbUrl,
            description: Value(photo.description),
            savedAt: clock.now().toUtc(),
          ),
        );
    return true;
  });

  @override
  Future<void> removeFavorite(String photoId) async {
    await (_db.delete(_db.favoritePhotos)..where((row) => row.id.equals(photoId))).go();
  }

  static FavoritePhoto _toEntity(FavoritePhotoRow row) => FavoritePhoto(
    photo: PhotoEntity(id: row.id, url: row.url, thumbUrl: row.thumbUrl, description: row.description),
    savedAt: row.savedAt.toUtc(),
  );
}
