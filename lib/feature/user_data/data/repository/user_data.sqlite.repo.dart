import 'package:mobile/_import.dart';
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;

class UserDataSqliteRepo implements IUserDataRepo {
  static const _table = UserDatabase.itemTable;

  @override
  Future<Map<int, UserItemState>> statesFor(ContentKind kind, Iterable<int> ids) async {
    final list = ids.toSet().toList();
    if (list.isEmpty) return {};
    final db = await UserDatabase.open();
    final result = <int, UserItemState>{};
    // SQLite limita o número de parâmetros: consulta em blocos.
    for (var i = 0; i < list.length; i += 500) {
      final chunk = list.sublist(i, i + 500 > list.length ? list.length : i + 500);
      final rows = await db.query(
        _table,
        where: 'kind = ? AND item_id IN (${List.filled(chunk.length, '?').join(',')})',
        whereArgs: [kind.name, ...chunk],
      );
      for (final row in rows) {
        final last = row['last_accessed_at'] as int?;
        result[row['item_id'] as int] = UserItemState(
          isFavorite: row['is_favorite'] == 1,
          lastAccessedAt: last != null ? DateTime.fromMillisecondsSinceEpoch(last) : null,
          accessCount: (row['access_count'] as int?) ?? 0,
        );
      }
    }
    return result;
  }

  Future<List<int>> _ids(ContentKind kind, String where, String orderBy) async {
    final db = await UserDatabase.open();
    final rows = await db.query(
      _table,
      columns: ['item_id'],
      where: 'kind = ? AND $where',
      whereArgs: [kind.name],
      orderBy: orderBy,
    );
    return rows.map((r) => r['item_id'] as int).toList();
  }

  @override
  Future<List<int>> favoriteIds(ContentKind kind) => _ids(kind, 'is_favorite = 1', 'item_id ASC');

  @override
  Future<List<int>> recentIds(ContentKind kind) =>
      _ids(kind, 'last_accessed_at IS NOT NULL', 'last_accessed_at DESC');

  @override
  Future<List<int>> mostAccessedIds(ContentKind kind) =>
      _ids(kind, 'access_count > 0', 'access_count DESC, last_accessed_at DESC');

  Future<void> _ensureRow(ContentKind kind, int id) async {
    final db = await UserDatabase.open();
    await db.insert(_table, {'kind': kind.name, 'item_id': id}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  @override
  Future<bool> toggleFavorite(ContentKind kind, int id) async {
    await _ensureRow(kind, id);
    final db = await UserDatabase.open();
    await db.rawUpdate(
      'UPDATE $_table SET is_favorite = CASE WHEN is_favorite = 1 THEN 0 ELSE 1 END WHERE kind = ? AND item_id = ?',
      [kind.name, id],
    );
    return (await statesFor(kind, [id]))[id]?.isFavorite ?? false;
  }

  @override
  Future<void> recordAccess(ContentKind kind, int id) async {
    await _ensureRow(kind, id);
    final db = await UserDatabase.open();
    await db.rawUpdate(
      'UPDATE $_table SET last_accessed_at = ?, access_count = access_count + 1 WHERE kind = ? AND item_id = ?',
      [DateTime.now().millisecondsSinceEpoch, kind.name, id],
    );
  }

  @override
  Future<String?> getPref(String key) async {
    final db = await UserDatabase.open();
    final rows = await db.query(UserDatabase.prefTable, where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  @override
  Future<void> setPref(String key, String value) async {
    final db = await UserDatabase.open();
    await db.insert(UserDatabase.prefTable, {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
