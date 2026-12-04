import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jdonuts_app/core/database/app_database.dart';

final catalogRefreshProvider = Provider<CatalogRefresh>(
  (ref) => CatalogRefresh(ref.watch(databaseProvider)),
);

class CatalogRefresh {
  new(this._database);

  final AppDatabase _database;
  Future<void>? _pending;

  Future<void> refresh() => _pending ??= _database
      .seed(refresh: true)
      .whenComplete(() => _pending = null);
}
