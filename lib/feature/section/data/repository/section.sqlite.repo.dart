import 'package:mobile/_import.dart';

class SectionSqliteRepo implements ISectionRepo {
  @override
  Future<Result<List<Section>>> findAll() async {
    try {
      final db = await ContentDatabase.open();
      final rows = await db.query('tb_sections', orderBy: 'name ASC');
      return Result.ok(rows.map(SectionMapper.toMapper).toList());
    } catch (e) {
      return Result.error(Exception(e.toString()));
    }
  }
}
