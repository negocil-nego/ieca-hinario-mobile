import 'package:mobile/_import.dart';

final class HymnGroupMapper {
  static HymnsGroup empty() {
    return HymnsGroup(id: 0, name: '', beginning: 0, finished: 0, section: SectionMapper.empty());
  }

  /// Grupo vindo de uma consulta com colunas `g_*` (join com tb_hymns_number).
  static HymnsGroup fromJoined(Map<String, Object?> row, Section section) {
    return HymnsGroup(
      id: row['g_id'] as int,
      name: row['g_name'] as String,
      beginning: row['g_beginning'] as int,
      finished: row['g_finished'] as int,
      section: section,
    );
  }

  static HymnsGroup toMapper(Map<String, Object?> row, Section section) {
    return HymnsGroup(
      id: row['id'] as int,
      name: row['name'] as String,
      beginning: row['beginning'] as int,
      finished: row['finished'] as int,
      section: section,
    );
  }
}

final class HymnNumberMapper {
  static HymnsNumber empty() {
    return HymnsNumber(id: 0, label: '', code: '', num: 0, hymnsGroup: HymnGroupMapper.empty());
  }

  static HymnsNumber toMapper(Map<String, Object?> row, HymnsGroup hymnsGroup) {
    return HymnsNumber(
      id: row['id'] as int,
      label: row['label'] as String,
      code: row['code'] as String,
      num: row['num'] as int,
      hymnsGroup: hymnsGroup,
      type: (row['type'] as String?) ?? HymnNumberType.normal,
      fileMusicXml: fileValue(row['file_music_xml']),
      fileMidi: fileValue(row['file_mdi']),
      // A coluna chama-se `flie_mp3` na tabela; aceita também `file_mp3`.
      fileMp3: fileValue(row['flie_mp3'] ?? row['file_mp3']),
      fileMusicImage: fileValue(row['file_music_image']),
    );
  }

  /// Texto vazio conta como "sem ficheiro".
  static String? fileValue(Object? value) {
    final s = (value as String?)?.trim();
    return (s == null || s.isEmpty) ? null : s;
  }
}

final class HymnContentMapper {
  static HymnsContent empty() {
    return HymnsContent(
      id: 0,
      typeStanza: '',
      content: '',
      position: 0,
      lang: '',
      hymnsNumber: HymnNumberMapper.empty(),
    );
  }

  static HymnsContent toMapper(Map<String, Object?> row, HymnsNumber hymnsNumber) {
    return HymnsContent(
      id: row['id'] as int,
      typeStanza: row['type_stanza'] as String,
      content: row['content'] as String,
      position: row['position'] as int,
      lang: row['lang'] as String,
      hymnsNumber: hymnsNumber,
    );
  }
}
