import 'package:mobile/_import.dart';

class LitanyTitle {
  final int id;
  final String name;
  final int position;
  final Section section;
  final DateTime? lastAccessedAt;
  final bool isFavorite;
  final int accessCount;

  const LitanyTitle({
    required this.id,
    required this.name,
    required this.position,
    required this.section,
    this.lastAccessedAt,
    this.isFavorite = false,
    this.accessCount = 0,
  });

  LitanyTitle withState(UserItemState state) => LitanyTitle(
        id: id,
        name: name,
        position: position,
        section: section,
        lastAccessedAt: state.lastAccessedAt,
        isFavorite: state.isFavorite,
        accessCount: state.accessCount,
      );
}
