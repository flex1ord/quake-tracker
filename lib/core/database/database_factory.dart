import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

/// Имя файла БД одно на всё приложение.
const String _databaseFileName = 'quake_tracker.sqlite';

/// Куда класть файл БД, если папку по умолчанию взять не удалось.
///
/// Задаётся при сборке: `flutter run --dart-define=QUAKE_DB_DIR=E:\tmp\db`.
/// Нужно для отладки на машинах, где каталог приложения в профиле
/// пользователя недоступен на запись (лок-даун-политики, песочницы).
const String _databaseDirectoryOverride = String.fromEnvironment(
  'QUAKE_DB_DIR',
);

/// Открывает соединение с БД для текущего изолята.
///
/// Правило проекта: SQLite-файл общий, а соединение у каждого изолята своё.
/// Поэтому вызывать эту функцию можно откуда угодно — из UI, из FCM-хендлера,
/// из workmanager-таска, — но результат нельзя никуда передавать.
///
/// На UI-изоляте `NativeDatabase.createInBackground` уводит дисковый I/O
/// в отдельный изолят, чтобы кадры не дёргались.
Future<AppDatabase> openAppDatabase() async {
  final executor = await _backgroundExecutor();
  return AppDatabase(executor);
}

/// Для тестов и разовых сценариев: БД целиком в памяти, без файлов.
AppDatabase openInMemoryDatabase() {
  return AppDatabase(
    NativeDatabase.memory(
      setup: (db) => db.execute('PRAGMA foreign_keys = ON;'),
    ),
  );
}

Future<QueryExecutor> _backgroundExecutor() async {
  final directory = _databaseDirectoryOverride.isEmpty
      ? await getApplicationSupportDirectory()
      : Directory(_databaseDirectoryOverride);
  final file = File(p.join(directory.path, _databaseFileName));

  // Папку поддержки приложения на свежей установке может не быть.
  if (!await file.parent.exists()) {
    await file.parent.create(recursive: true);
  }

  return NativeDatabase.createInBackground(
    file,
    setup: (db) {
      // WAL обязателен: один файл читают и пишут несколько изолятов.
      db.execute('PRAGMA journal_mode = WAL;');
      // Не падаем сразу, если коллега держит блокировку на запись.
      db.execute('PRAGMA busy_timeout = 5000;');
      db.execute('PRAGMA foreign_keys = ON;');
      db.execute('PRAGMA synchronous = NORMAL;');
    },
  );
}
