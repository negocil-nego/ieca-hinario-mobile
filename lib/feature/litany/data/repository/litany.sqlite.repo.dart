import 'package:mobile/_import.dart';

class LitanySqliteRepo implements ILitanyRepo {
  static const _titles = 'tb_litany_title';
  static const _contents = 'tb_litany_content';

  Future<Result<R>> _run<R>(Future<R> Function() body) async {
    try {
      return Result.ok(await body());
    } catch (e) {
      return Result.error(Exception(e.toString()));
    }
  }

  @override
  Future<Result<List<LitanyTitle>>> findBySection(Section section) => _run(() async {
        final db = await ContentDatabase.open();
        final rows = await db.query(_titles, where: 'section_id = ?', whereArgs: [section.id], orderBy: 'position ASC');
        return rows.map((r) => LitanyMapper.toMapper(r, section)).toList();
      });

  @override
  Future<Result<List<LitanyTitle>>> findByIds(Section section, List<int> ids) => _run(() async {
        if (ids.isEmpty) return <LitanyTitle>[];
        final db = await ContentDatabase.open();
        final rows = await db.query(
          _titles,
          where: 'section_id = ? AND id IN (${List.filled(ids.length, '?').join(',')})',
          whereArgs: [section.id, ...ids],
          orderBy: 'position ASC',
        );
        return rows.map((r) => LitanyMapper.toMapper(r, section)).toList();
      });

  @override
  Future<Result<List<LitanyTitle>>> search(String search, Section section) => _run(() async {
        final db = await ContentDatabase.open();
        final like = '%${search.trim()}%';
        final rows = await db.rawQuery('''
          SELECT DISTINCT t.*
          FROM $_titles t
          LEFT JOIN $_contents c ON c.litany_title_id = t.id
          WHERE t.section_id = ? AND (c.content LIKE ? OR t.name LIKE ?)
          ORDER BY t.position ASC
        ''', [section.id, like, like]);
        return rows.map((r) => LitanyMapper.toMapper(r, section)).toList();
      });

  Future<Result<LitanyTitle?>> _neighbour(LitanyTitle current, String op, String order) => _run(() async {
        final db = await ContentDatabase.open();
        final rows = await db.query(
          _titles,
          where: 'section_id = ? AND position $op ?',
          whereArgs: [current.section.id, current.position],
          orderBy: 'position $order',
          limit: 1,
        );
        return rows.isEmpty ? null : LitanyMapper.toMapper(rows.first, current.section);
      });

  @override
  Future<Result<LitanyTitle?>> findNext(LitanyTitle current) => _neighbour(current, '>', 'ASC');

  @override
  Future<Result<LitanyTitle?>> findPrevious(LitanyTitle current) => _neighbour(current, '<', 'DESC');

  @override
  Future<Result<List<LitanyContent>>> findContents(LitanyTitle title) => _run(() async {
        final db = await ContentDatabase.open();
        final rows = await db.query(_contents, where: 'litany_title_id = ?', whereArgs: [title.id], orderBy: 'id ASC');
        return rows.map((r) => LitanyContentMapper.toMapper(r, title)).toList();
      });

  @override
  Future<Result<LitanyContent>> findFirstContent(LitanyTitle title) async {
    final result = await findContents(title);
    return result.when(
      ok: (list) => list.isEmpty ? Result.error(Exception('Sem conteúdo')) : Result.ok(list.first),
      error: Result.error,
    );
  }

  @override
  Future<int> countBySection(Section section) async {
    try {
      final db = await ContentDatabase.open();
      final rows = await db.rawQuery('SELECT COUNT(*) AS cnt FROM $_titles WHERE section_id = ?', [section.id]);
      return (rows.first['cnt'] as int?) ?? 0;
    } catch (_) {
      return 0;
    }
  }
}
