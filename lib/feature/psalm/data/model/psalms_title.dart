import 'package:mobile/_import.dart';

class PsalmsTitle {
  final int id;
  final String name;
  final int position;
  final Section section;
  final DateTime? lastAccessedAt;
  final bool isFavorite;
  final int accessCount;

  const PsalmsTitle({
    required this.id,
    required this.name,
    required this.position,
    required this.section,
    this.lastAccessedAt,
    this.isFavorite = false,
    this.accessCount = 0,
  });

  PsalmsTitle withState(UserItemState state) => PsalmsTitle(
        id: id,
        name: name,
        position: position,
        section: section,
        lastAccessedAt: state.lastAccessedAt,
        isFavorite: state.isFavorite,
        accessCount: state.accessCount,
      );
}
