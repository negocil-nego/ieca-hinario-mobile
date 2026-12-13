import 'package:mobile/_import.dart';

final class HymnContentTypeStanza {
  HymnContentTypeStanza._();

  static const String verse = 'VERSE';
  static const String choir = 'CHOIR';
}

class HymnsContent {
  final int id;
  final int position;
  final String content;
  final String typeStanza;
  final String lang;
  final HymnsNumber hymnsNumber;

  const HymnsContent({
    required this.id,
    required this.position,
    required this.content,
    this.typeStanza = HymnContentTypeStanza.verse,
    required this.lang,
    required this.hymnsNumber,
  });

  bool get isChoir => typeStanza == HymnContentTypeStanza.choir;
}
