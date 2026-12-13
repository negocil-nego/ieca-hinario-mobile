import 'package:mobile/_import.dart';

final class HymnNumberType {
  HymnNumberType._();

  static const String normal = 'NORMAL';
  static const String additional = 'ADICIONAL';
}

class HymnsNumber {
  final int id;
  final int num;
  final String code;
  final String label;
  final String type;
  final HymnsGroup hymnsGroup;
  final DateTime? lastAccessedAt;
  final bool isFavorite;
  final int accessCount;

  /// Partitura em MusicXML (URL ou caminho no Storage do Supabase).
  final String? fileMusicXml;

  /// Ficheiro MIDI (coluna `file_mdi`).
  final String? fileMidi;

  /// Gravação em MP3 (coluna `flie_mp3`, com o nome tal como está na tabela).
  final String? fileMp3;

  /// Imagem da partitura (coluna `file_music_image`).
  final String? fileMusicImage;

  const HymnsNumber({
    required this.id,
    required this.num,
    required this.code,
    required this.label,
    required this.hymnsGroup,
    this.type = HymnNumberType.normal,
    this.lastAccessedAt,
    this.isFavorite = false,
    this.accessCount = 0,
    this.fileMusicXml,
    this.fileMidi,
    this.fileMp3,
    this.fileMusicImage,
  });

  /// Tem partitura ou áudio para mostrar.
  bool get hasMedia => fileMusicXml != null || fileMidi != null || fileMp3 != null || fileMusicImage != null;

  HymnsNumber withMedia({String? fileMusicXml, String? fileMidi, String? fileMp3, String? fileMusicImage}) =>
      HymnsNumber(
        id: id,
        num: num,
        code: code,
        label: label,
        hymnsGroup: hymnsGroup,
        type: type,
        lastAccessedAt: lastAccessedAt,
        isFavorite: isFavorite,
        accessCount: accessCount,
        fileMusicXml: fileMusicXml,
        fileMidi: fileMidi,
        fileMp3: fileMp3,
        fileMusicImage: fileMusicImage,
      );

  @override
  String toString() {
    return 'HymnsNumber{id: $id, num: $num, code: $code, label: $label, hymnsGroup: $hymnsGroup}';
  }

  HymnsNumber withState(UserItemState state) => HymnsNumber(
    id: id,
    num: num,
    code: code,
    label: label,
    hymnsGroup: hymnsGroup,
    type: type,
    lastAccessedAt: state.lastAccessedAt,
    isFavorite: state.isFavorite,
    accessCount: state.accessCount,
    fileMusicXml: fileMusicXml,
    fileMidi: fileMidi,
    fileMp3: fileMp3,
    fileMusicImage: fileMusicImage,
  );
}
