import 'package:mobile/_import.dart';

class PsalmSqliteRepo implements IPsalmRepo {
  static const _titles = 'tb_psalms_title';
  static const _contents = 'tb_psalms_content';

  Future<Result<R>> _run<R>(Future<R> Function() body) async {
    try {
      return Result.ok(await body());
    } catch (e) {
      return Result.error(Exception(e.toString()));
    }
  }

  @override
  Future<Result<List<PsalmsTitle>>> findBySection(Section section) => _run(() async {
        final db = await ContentDatabase.open();
        final rows = await db.query(_titles, where: 'section_id = ?', whereArgs: [section.id], orderBy: 'position ASC');
        return rows.map((r) => PsalmsMapper.toMapper(r, section)).toList();
      });

  @override
  Future<Result<List<PsalmsTitle>>> findByIds(Section section, List<int> ids) => _run(() async {
        if (ids.isEmpty) return <PsalmsTitle>[];
        final db = await ContentDatabase.open();
        final rows = await db.query(
          _titles,
          where: 'section_id = ? AND id IN (${List.filled(ids.length, '?').join(',')})',
          whereArgs: [section.id, ...ids],
          orderBy: 'position ASC',
        );
        return rows.map((r) => PsalmsMapper.toMapper(r, section)).toList();
      });

  @override
  Future<Result<List<PsalmsTitle>>> search(String search, Section section) => _run(() async {
        final db = await ContentDatabase.open();
        final like = '%${search.trim()}%';
        final rows = await db.rawQuery('''
          SELECT DISTINCT t.*
          FROM $_titles t
          LEFT JOIN $_contents c ON c.psalms_title_id = t.id
          WHERE t.section_id = ? AND (c.content LIKE ? OR t.name LIKE ?)
          ORDER BY t.position ASC
        ''', [section.id, like, like]);
        return rows.map((r) => PsalmsMapper.toMapper(r, section)).toList();
      });

  Future<Result<PsalmsTitle?>> _neighbour(PsalmsTitle current, String op, String order) => _run(() async {
        final db = await ContentDatabase.open();
        final rows = await db.query(
          _titles,
          where: 'section_id = ? AND position $op ?',
          whereArgs: [current.section.id, current.position],
          orderBy: 'position $order',
          limit: 1,
        );
        return rows.isEmpty ? null : PsalmsMapper.toMapper(rows.first, current.section);
      });

  @override
  Future<Result<PsalmsTitle?>> findNext(PsalmsTitle current) => _neighbour(current, '>', 'ASC');

  @override
  Future<Result<PsalmsTitle?>> findPrevious(PsalmsTitle current) => _neighbour(current, '<', 'DESC');

  @override
  Future<Result<List<PsalmsContent>>> findContents(PsalmsTitle title) => _run(() async {
        final db = await ContentDatabase.open();
        final rows = await db.query(_contents, where: 'psalms_title_id = ?', whereArgs: [title.id], orderBy: 'position ASC');
        return rows.map((r) => PsalmsContentMapper.toMapper(r, title)).toList();
      });

  @override
  Future<Result<PsalmsContent>> findFirstContent(PsalmsTitle title) async {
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
