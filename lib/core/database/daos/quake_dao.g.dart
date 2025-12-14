// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quake_dao.dart';

// ignore_for_file: type=lint
mixin _$QuakeDaoMixin on DatabaseAccessor<AppDatabase> {
  $QuakesTable get quakes => attachedDatabase.quakes;
  QuakeDaoManager get managers => QuakeDaoManager(this);
}

class QuakeDaoManager {
  final _$QuakeDaoMixin _db;
  QuakeDaoManager(this._db);
  $$QuakesTableTableManager get quakes =>
      $$QuakesTableTableManager(_db.attachedDatabase, _db.quakes);
}
