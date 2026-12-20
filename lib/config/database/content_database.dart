import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:package_info_plus/package_info_plus.dart';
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
  static const _buildPref = 'content_db_build';

  static Future<Database>? _instance;

  static Future<Database> open() => _instance ??= _open();

  /// Usa [db] em vez do ficheiro real (apenas para testes).
  @visibleForTesting
  static void useForTesting(Database db) => _instance = Future.value(db);

  static Future<Database> _open() async {
    final path = join(await getDatabasesPath(), fileName);
    final file = File(path);
    final userDb = await UserDatabase.open();
    final build = await _appBuild();

    // Caminho rápido (quase todos os arranques): a mesma versão da app já copiou o
    // ficheiro, por isso não se lê o asset de 1,6 MB nem se calcula a impressão digital.
    // Em debug verifica-se sempre, porque o app.db pode mudar sem mudar a versão.
    if (!kDebugMode && file.existsSync() && await _pref(userDb, _buildPref) == build) {
      return openDatabase(path, readOnly: true);
    }

    final bundle = await rootBundle.load(assetPath);
    final bytes = bundle.buffer.asUint8List(bundle.offsetInBytes, bundle.lengthInBytes);
    // Fora da thread da interface: em CPUs fracas (Cortex-A7) o ciclo pelos bytes nota-se.
    final bundledVersion = await compute(_fingerprint, bytes);

    if (!file.existsSync() || await _pref(userDb, _versionPref) != bundledVersion) {
      await LegacyUserData.importFrom(path, userDb);
      await file.writeAsBytes(bytes, flush: true);
      await _setPref(userDb, _versionPref, bundledVersion);
    }
    await _setPref(userDb, _buildPref, build);

    return openDatabase(path, readOnly: true);
  }

  static Future<String> _appBuild() async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version}+${info.buildNumber}';
  }

  static Future<String?> _pref(Database userDb, String key) async {
    final rows = await userDb.query(UserDatabase.prefTable, where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  static Future<void> _setPref(Database userDb, String key, String value) =>
      userDb.insert(UserDatabase.prefTable, {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);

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
