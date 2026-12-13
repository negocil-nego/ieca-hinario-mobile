import 'package:flutter/foundation.dart';
import 'package:mobile/_import.dart';

Future<Result<R>> _run<R>(Future<R> Function() body) => Result.guard(body, label: 'hinos (sqlite)');

String _marks(int n) => List.filled(n, '?').join(',');

class HymnGroupSqliteRepo implements IHymnGroupRepo {
  Future<Result<List<HymnsGroup>>> _byType(Section section, String type) => _run(() async {
    final db = await ContentDatabase.open();
    final rows = await db.query(
      'tb_hymns_group',
      where: 'section_id = ? AND type = ?',
      whereArgs: [section.id, type],
      orderBy: 'id ASC',
    );
    return rows.map((r) => HymnGroupMapper.toMapper(r, section)).toList();
  });

  @override
  Future<Result<List<HymnsGroup>>> findBySection(Section section) => _byType(section, HymnNumberType.normal);

  @override
  Future<Result<List<HymnsGroup>>> findAdditionalBySection(Section section) =>
      _byType(section, HymnNumberType.additional);
}

class HymnNumberSqliteRepo implements IHymnNumberRepo {
  static const _withGroup = '''
    SELECT hn.*, hg.id AS g_id, hg.name AS g_name, hg.beginning AS g_beginning, hg.finished AS g_finished
    FROM tb_hymns_number hn
    INNER JOIN tb_hymns_group hg ON hn.hymns_group_id = hg.id
  ''';

  HymnsNumber _mapJoined(Map<String, Object?> row, Section section) =>
      HymnNumberMapper.toMapper(row, HymnGroupMapper.fromJoined(row, section));

  Future<Result<List<HymnsNumber>>> _byGroup(HymnsGroup group, String type) => _run(() async {
    final db = await ContentDatabase.open();
    final rows = await db.query(
      'tb_hymns_number',
      where: 'hymns_group_id = ? AND type = ?',
      whereArgs: [group.id, type],
      orderBy: 'num ASC',
    );
    return rows.map((r) => HymnNumberMapper.toMapper(r, group)).toList();
  });

  @override
  Future<Result<List<HymnsNumber>>> findByHymnsGroup(HymnsGroup group) => _byGroup(group, HymnNumberType.normal);

  @override
  Future<Result<List<HymnsNumber>>> findAdditionalByGroup(HymnsGroup group) =>
      _byGroup(group, HymnNumberType.additional);

  @override
  Future<Result<List<HymnsNumber>>> findByIds(Section section, List<int> ids) => _run(() async {
    if (ids.isEmpty) return <HymnsNumber>[];
    final db = await ContentDatabase.open();
    final rows = await db.rawQuery(
      '$_withGroup WHERE hg.section_id = ? AND hn.id IN (${_marks(ids.length)}) ORDER BY hn.num ASC',
      [section.id, ...ids],
    );
    return rows.map((r) => _mapJoined(r, section)).toList();
  });

  Future<Result<HymnsNumber?>> _neighbour(HymnsNumber current, String op, String order) => _run(() async {
    final section = current.hymnsGroup.section;
    final db = await ContentDatabase.open();
    final rows = await db.rawQuery(
      '$_withGroup WHERE hg.section_id = ? AND hn.num $op ? AND hn.type = ? ORDER BY hn.num $order LIMIT 1',
      [section.id, current.num, HymnNumberType.normal],
    );
    return rows.isEmpty ? null : _mapJoined(rows.first, section);
  });

  @override
  Future<Result<HymnsNumber?>> findNext(HymnsNumber current) => _neighbour(current, '>', 'ASC');

  @override
  Future<Result<HymnsNumber?>> findPrevious(HymnsNumber current) => _neighbour(current, '<', 'DESC');

  @override
  Future<Result<HymnsNumber?>> findByNumberAndSection(int num, Section section) => _run(() async {
    final db = await ContentDatabase.open();
    final rows = await db.rawQuery(
      '$_withGroup WHERE hg.section_id = ? AND hn.num = ? '
      'ORDER BY CASE WHEN hn.type = ? THEN 0 ELSE 1 END LIMIT 1',
      [section.id, num, HymnNumberType.normal],
    );
    return rows.isEmpty ? null : _mapJoined(rows.first, section);
  });

  @override
  Future<int> countBySection(Section section) async {
    try {
      final db = await ContentDatabase.open();
      final rows = await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM tb_hymns_number hn '
        'INNER JOIN tb_hymns_group hg ON hn.hymns_group_id = hg.id '
        'WHERE hg.section_id = ? AND hn.type = ?',
        [section.id, HymnNumberType.normal],
      );
      return (rows.first['cnt'] as int?) ?? 0;
    } on Exception catch (e) {
      debugPrint('Contagem de hinos falhou: $e');
      return 0;
    }
  }
}

class HymnContentSqliteRepo implements IHymnContentRepo {
  @override
  Future<Result<List<HymnsContent>>> findByHymnsNumber(HymnsNumber number) => _run(() async {
    final db = await ContentDatabase.open();
    final rows = await db.query(
      'tb_hymns_content',
      where: 'hymns_number_id = ?',
      whereArgs: [number.id],
      orderBy: 'position ASC',
    );
    return rows.map((r) => HymnContentMapper.toMapper(r, number)).toList();
  });

  @override
  Future<Result<List<HymnsContent>>> search(String search, Section section) => _run(() async {
    final db = await ContentDatabase.open();
    final trimmed = search.trim();
    final like = '%$trimmed%';
    final rows = await db.rawQuery(
      '''
          SELECT c.*,
            n.id AS n_id, n.num AS n_num, n.code AS n_code, n.label AS n_label, n.type AS n_type,
            g.id AS g_id, g.name AS g_name, g.beginning AS g_beginning, g.finished AS g_finished
          FROM tb_hymns_content c
          INNER JOIN tb_hymns_number n ON c.hymns_number_id = n.id
          INNER JOIN tb_hymns_group g ON n.hymns_group_id = g.id
          WHERE g.section_id = ?
            AND (c.content LIKE ? OR CAST(n.num AS TEXT) LIKE ? OR n.label LIKE ?)
          GROUP BY c.hymns_number_id
          ORDER BY
            CASE WHEN CAST(n.num AS TEXT) = ? THEN 0 WHEN CAST(n.num AS TEXT) LIKE ? THEN 1 ELSE 2 END,
            n.num ASC, c.position ASC
        ''',
      [section.id, like, like, like, trimmed, like],
    );
    return rows.map((row) {
      final number = HymnsNumber(
        id: row['n_id'] as int,
        num: row['n_num'] as int,
        code: row['n_code'] as String,
        label: row['n_label'] as String,
        type: (row['n_type'] as String?) ?? HymnNumberType.normal,
        hymnsGroup: HymnGroupMapper.fromJoined(row, section),
      );
      return HymnContentMapper.toMapper(row, number);
    }).toList();
  });
}
