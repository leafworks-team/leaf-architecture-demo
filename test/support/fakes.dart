import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:architecture_sample/core/config/app_config.dart';
import 'package:architecture_sample/domain/entities/favorite_photo.dart';
import 'package:architecture_sample/domain/entities/photo_entity.dart';
import 'package:architecture_sample/domain/entities/photo_failure.dart';
import 'package:architecture_sample/domain/repositories/favorite_repository.dart';
import 'package:architecture_sample/domain/repositories/photo_repository.dart';
import 'package:clock/clock.dart';
import 'package:leaf_architecture/leaf_architecture.dart';
import 'package:leaf_architecture/network.dart';

const testAppConfig = AppConfig(baseUrl: 'https://api.test', accessKey: 'test-key');

PhotoEntity testPhoto(String id, {String? description}) =>
    PhotoEntity(id: id, url: 'https://img.test/$id', thumbUrl: 'https://img.test/$id/t', description: description);

Map<String, Object?> photoJson(String id, {String? description}) => {
  'id': id,
  'description': description,
  'urls': {'regular': 'https://img.test/$id', 'thumb': 'https://img.test/$id/t'},
};

/// Answers every request with [status] and [body], or fails the connection when [status] is null.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.status, [this.body = const []]);

  final int? status;
  final Object body;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final status = this.status;
    if (status == null) throw DioException.connectionError(requestOptions: options, reason: 'offline');
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Replaces [PhotoRepository] so view model and widget tests need no network.
class FakePhotoRepository implements PhotoRepository {
  final pages = <int, Object>{}; // page -> List<PhotoEntity> or PhotoFailure
  final byId = <String, Object>{}; // id -> PhotoEntity or PhotoFailure

  @override
  Future<List<PhotoEntity>> getPhotos(int page, int perPage) async => switch (pages[page]) {
    final PhotoFailure failure => throw failure,
    final List<PhotoEntity> photos => photos,
    _ => const [],
  };

  @override
  Future<PhotoEntity> getPhoto(String id) async => switch (byId[id]) {
    final PhotoFailure failure => throw failure,
    final PhotoEntity photo => photo,
    _ => throw const PhotoFailure(PhotoFailureKind.unknown),
  };
}

/// In-memory [FavoriteRepository] with optional hooks for testing pending and error states.
class MemoryFavoriteRepository implements FavoriteRepository {
  MemoryFavoriteRepository([List<FavoritePhoto>? initial]) {
    if (initial != null) {
      for (final item in initial) {
        _items[item.photo.id] = item;
      }
    }
  }

  final _items = <String, FavoritePhoto>{};
  final _controller = StreamController<List<FavoritePhoto>>.broadcast();

  Object? nextError;
  Completer<void>? gate;
  int toggleCalls = 0;

  List<FavoritePhoto> get current {
    final list = _items.values.toList()..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return list;
  }

  @override
  Stream<List<FavoritePhoto>> watchFavorites() async* {
    yield current;
    yield* _controller.stream;
  }

  @override
  Future<bool> toggleFavorite(PhotoEntity photo) async {
    toggleCalls++;
    if (gate != null) await gate!.future;
    if (nextError != null) throw nextError!;
    final existed = _items.remove(photo.id) != null;
    if (!existed) {
      _items[photo.id] = FavoritePhoto(photo: photo, savedAt: clock.now().toUtc());
    }
    _controller.add(current);
    return !existed;
  }

  @override
  Future<void> removeFavorite(String photoId) async {
    if (gate != null) await gate!.future;
    if (nextError != null) throw nextError!;
    _items.remove(photoId);
    _controller.add(current);
  }

  Future<void> dispose() => _controller.close();
}

/// In-memory [StorageService] fake so tests do not touch disk or platform channels.
class MemoryStorageService implements StorageService {
  final plain = <String, dynamic>{};
  final secure = <String, String>{};

  @override
  Future<void> clear() async {
    plain.clear();
    secure.clear();
  }

  @override
  Future<void> delete(String key) async => plain.remove(key);

  @override
  Future<void> deleteSecure(String key) async => secure.remove(key);

  @override
  T? read<T>(String key) => plain[key] as T?;

  @override
  Future<String?> readSecure(String key) async => secure[key];

  @override
  Future<void> write(String key, dynamic value) async => plain[key] = value;

  @override
  Future<void> writeSecure(String key, String value) async => secure[key] = value;
}
