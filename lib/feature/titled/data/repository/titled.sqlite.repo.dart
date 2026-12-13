import 'package:mobile/_import.dart';

/// Implementação SQLite (base `app.db`) partilhada por litanias, salmos e invocações.
class TitledSqliteRepo<T extends TitledItem<T>, C> implements ITitledRepo<T, C> {
  const TitledSqliteRepo(this.tables);

  final TitledTables<T, C> tables;

  Future<Result<R>> _guard<R>(Future<R> Function() body) => Result.guard(body, label: tables.titles);

  List<T> _map(List<Map<String, Object?>> rows, Section section) => rows.map((r) => tables.title(r, section)).toList();

  @override
  Future<Result<List<T>>> findBySection(Section section) => _guard(() async {
    final db = await ContentDatabase.open();
    final rows = await db.query(
      tables.titles,
      where: 'section_id = ?',
      whereArgs: [section.id],
      orderBy: 'position ASC',
    );
    return _map(rows, section);
  });

  @override
  Future<Result<List<T>>> findByIds(Section section, List<int> ids) => _guard(() async {
    if (ids.isEmpty) return <T>[];
    final db = await ContentDatabase.open();
    final rows = await db.query(
      tables.titles,
      where: 'section_id = ? AND id IN (${List.filled(ids.length, '?').join(',')})',
      whereArgs: [section.id, ...ids],
      orderBy: 'position ASC',
    );
    return _map(rows, section);
  });

  @override
  Future<Result<List<T>>> search(String search, Section section) => _guard(() async {
    final db = await ContentDatabase.open();
    final like = '%${search.trim()}%';
    final rows = await db.rawQuery(
      '''
      SELECT DISTINCT t.*
      FROM ${tables.titles} t
      LEFT JOIN ${tables.contents} c ON c.${tables.foreignKey} = t.id
      WHERE t.section_id = ? AND (c.content LIKE ? OR t.name LIKE ?)
      ORDER BY t.position ASC
      ''',
      [section.id, like, like],
    );
    return _map(rows, section);
  });

  Future<Result<T?>> _neighbour(T current, {required bool next}) => _guard(() async {
    final db = await ContentDatabase.open();
    final rows = await db.query(
      tables.titles,
      where: 'section_id = ? AND position ${next ? '>' : '<'} ?',
      whereArgs: [current.section.id, current.position],
      orderBy: 'position ${next ? 'ASC' : 'DESC'}',
      limit: 1,
    );
    return rows.isEmpty ? null : tables.title(rows.first, current.section);
  });

  @override
  Future<Result<T?>> findNext(T current) => _neighbour(current, next: true);

  @override
  Future<Result<T?>> findPrevious(T current) => _neighbour(current, next: false);

  @override
  Future<Result<List<C>>> findContents(T title) => _guard(() async {
    final db = await ContentDatabase.open();
    final rows = await db.query(
      tables.contents,
      where: '${tables.foreignKey} = ?',
      whereArgs: [title.id],
      orderBy: '${tables.contentOrder} ASC',
    );
    return rows.map((r) => tables.content(r, title)).toList();
  });

  @override
  Future<Result<C>> findFirstContent(T title) async => firstOrError(await findContents(title));

  @override
  Future<int> countBySection(Section section) async {
    final result = await _guard(() async {
      final db = await ContentDatabase.open();
      final rows = await db.rawQuery('SELECT COUNT(*) AS cnt FROM ${tables.titles} WHERE section_id = ?', [section.id]);
      return (rows.first['cnt'] as int?) ?? 0;
    });
    return result.when(ok: (n) => n, error: (_) => 0);
  }
}
