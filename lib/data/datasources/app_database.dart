import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase(driftDatabase(name: 'architecture_sample'));
  ref.onDispose(database.close);
  return database;
}

@DataClassName('FavoritePhotoRow')
class FavoritePhotos extends Table {
  TextColumn get id => text()();
  TextColumn get url => text()();
  TextColumn get thumbUrl => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [FavoritePhotos])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // Add incremental schema migrations here whenever schemaVersion increases.
    },
  );
}
