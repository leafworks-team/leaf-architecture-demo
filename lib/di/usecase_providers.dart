import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/repositories/favorite_repository_impl.dart';
import '../data/repositories/photo_repository_impl.dart';
import '../data/repositories/settings_repository_impl.dart';
import '../domain/usecases/favorite_usecase.dart';
import '../domain/usecases/photo_usecase.dart';
import '../domain/usecases/settings_usecase.dart';

part 'usecase_providers.g.dart';

@riverpod
PhotoUseCase photoUseCase(Ref ref) => PhotoUseCase(ref.watch(photoRepositoryProvider));

@riverpod
FavoriteUseCase favoriteUseCase(Ref ref) => FavoriteUseCase(ref.watch(favoriteRepositoryProvider));

@riverpod
SettingsUseCase settingsUseCase(Ref ref) => SettingsUseCase(ref.watch(settingsRepositoryProvider));
