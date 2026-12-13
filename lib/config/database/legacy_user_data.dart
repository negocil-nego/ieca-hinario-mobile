import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'user_database.dart';

/// Versões antigas guardavam favoritos e acessos dentro das tabelas de
/// conteúdo (`is_favorite`, `last_accessed_at`, `access_count`) e a secção
/// ativa em `tb_sections.is_active`. Isto copia esses dados para [UserDatabase]
/// uma única vez, antes de o ficheiro de conteúdo ser substituído.
final class LegacyUserData {
  LegacyUserData._();

  static const _doneKey = 'legacy_imported';

  static const _tables = {
    'hymn': 'tb_hymns_number',
    'invocation': 'tb_invocation_title',
    'litany': 'tb_litany_title',
    'psalm': 'tb_psalms_title',
  };

  static Future<void> importFrom(String contentPath, Database userDb) async {
    final done = await userDb.query(UserDatabase.prefTable, where: 'key = ?', whereArgs: [_doneKey]);
    if (done.isNotEmpty) return;

    Database? legacy;
    try {
      legacy = await openDatabase(contentPath, readOnly: true, singleInstance: false);
      await userDb.transaction((txn) async {
        for (final entry in _tables.entries) {
          final rows = await legacy!.rawQuery(
            'SELECT id, is_favorite, last_accessed_at, access_count FROM ${entry.value} '
            'WHERE is_favorite = 1 OR access_count > 0 OR last_accessed_at IS NOT NULL',
          );
          for (final row in rows) {
            await txn.insert(UserDatabase.itemTable, {
              'kind': entry.key,
              'item_id': row['id'],
              'is_favorite': row['is_favorite'] ?? 0,
              'last_accessed_at': row['last_accessed_at'],
              'access_count': row['access_count'] ?? 0,
            }, conflictAlgorithm: ConflictAlgorithm.replace);
          }
        }
        final active = await legacy!.query('tb_sections', columns: ['code'], where: 'is_active = 1', limit: 1);
        if (active.isNotEmpty) {
          await txn.insert(UserDatabase.prefTable, {
            'key': 'section_code',
            'value': active.first['code'],
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      });
    } on DatabaseException catch (e) {
      // Ficheiro antigo sem as colunas esperadas: nada a importar.
      debugPrint('Dados antigos não importados: $e');
    } finally {
      await legacy?.close();
    }
    await userDb.insert(UserDatabase.prefTable, {
      'key': _doneKey,
      'value': '1',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
