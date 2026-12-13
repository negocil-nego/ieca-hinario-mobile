import 'package:flutter/foundation.dart';
import 'package:path/path.dart' show join;
import 'package:sqflite/sqflite.dart';

/// Base de dados local do utilizador: favoritos, histórico de acessos e
/// preferências. Fica sempre em SQLite, seja qual for a origem do conteúdo.
final class UserDatabase {
  UserDatabase._();

  static const fileName = 'user.db';
  static const itemTable = 'tb_user_item';
  static const prefTable = 'tb_user_pref';

  static Future<Database>? _instance;

  static Future<Database> open() => _instance ??= _open();

  /// Usa [db] em vez do ficheiro real (apenas para testes).
  @visibleForTesting
  static Future<void> useForTesting(Database db) async {
    await createSchema(db);
    _instance = Future.value(db);
  }

  static Future<Database> _open() async {
    final path = join(await getDatabasesPath(), fileName);
    return openDatabase(path, version: 1, onCreate: (db, _) => createSchema(db));
  }

  static Future<void> createSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $itemTable (
        kind TEXT NOT NULL,
        item_id INTEGER NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        last_accessed_at INTEGER,
        access_count INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (kind, item_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $prefTable (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
  }
}
