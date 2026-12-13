import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' show join;
import 'package:sqflite/sqflite.dart';

import 'legacy_user_data.dart';
import 'user_database.dart';

/// Base de dados de conteúdo empacotada em `assets/db/app.db`.
///
/// Como os dados do utilizador vivem em [UserDatabase], este ficheiro pode ser
/// substituído sempre que a app traz uma versão nova do hinário.
final class ContentDatabase {
  ContentDatabase._();

  static const fileName = 'app.db';
  static const assetPath = 'assets/db/app.db';
  static const _versionPref = 'content_db_version';

  static Future<Database>? _instance;

  static Future<Database> open() => _instance ??= _open();

  /// Usa [db] em vez do ficheiro real (apenas para testes).
  @visibleForTesting
  static void useForTesting(Database db) => _instance = Future.value(db);

  static Future<Database> _open() async {
    final path = join(await getDatabasesPath(), fileName);
    final file = File(path);
    final bundle = await rootBundle.load(assetPath);
    final bytes = bundle.buffer.asUint8List(bundle.offsetInBytes, bundle.lengthInBytes);
    final bundledVersion = _fingerprint(bytes);

    final userDb = await UserDatabase.open();
    final stored = await userDb.query(UserDatabase.prefTable, where: 'key = ?', whereArgs: [_versionPref]);
    final storedVersion = stored.isEmpty ? null : stored.first['value'] as String?;

    if (!await file.exists() || storedVersion != bundledVersion) {
      await LegacyUserData.importFrom(path, userDb);
      await file.writeAsBytes(bytes, flush: true);
      await userDb.insert(
        UserDatabase.prefTable,
        {'key': _versionPref, 'value': bundledVersion},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    return openDatabase(path, readOnly: true);
  }

  /// FNV-1a de 32 bits: muda quando o ficheiro empacotado muda.
  static String _fingerprint(Uint8List bytes) {
    var hash = 0x811c9dc5;
    for (final b in bytes) {
      hash ^= b;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return '${bytes.length}-${hash.toRadixString(16)}';
  }
}
