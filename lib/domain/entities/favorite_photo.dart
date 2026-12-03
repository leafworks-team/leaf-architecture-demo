import 'photo_entity.dart';

/// A photo saved to local favorites with the timestamp when it was added.
class FavoritePhoto {
  const FavoritePhoto({required this.photo, required this.savedAt});

  final PhotoEntity photo;
  final DateTime savedAt;

  @override
  bool operator ==(Object other) => other is FavoritePhoto && other.photo == photo && other.savedAt == savedAt;

  @override
  int get hashCode => Object.hash(photo, savedAt);
}
