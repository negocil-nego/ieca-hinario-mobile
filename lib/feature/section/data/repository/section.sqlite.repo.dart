import 'package:mobile/_import.dart';

class SectionSqliteRepo implements ISectionRepo {
  const SectionSqliteRepo();

  @override
  Future<Result<List<Section>>> findAll() => Result.guard(label: 'secções (sqlite)', () async {
    final db = await ContentDatabase.open();
    final rows = await db.query('tb_sections', orderBy: 'name ASC');
    return rows.map(SectionMapper.toMapper).toList();
  });
}
