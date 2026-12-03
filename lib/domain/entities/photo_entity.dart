class PhotoEntity {
  const PhotoEntity({required this.id, required this.url, required this.thumbUrl, this.description});

  final String id;
  final String url;
  final String thumbUrl;
  final String? description;

  @override
  bool operator ==(Object other) =>
      other is PhotoEntity &&
      other.id == id &&
      other.url == url &&
      other.thumbUrl == thumbUrl &&
      other.description == description;

  @override
  int get hashCode => Object.hash(id, url, thumbUrl, description);
}
