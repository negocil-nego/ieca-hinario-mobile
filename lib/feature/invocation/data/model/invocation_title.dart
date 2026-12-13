import 'package:mobile/_import.dart';

class InvocationTitle implements TitledItem<InvocationTitle> {
  @override
  final int id;
  @override
  final String name;
  @override
  final int position;
  @override
  final Section section;
  final DateTime? lastAccessedAt;
  @override
  final bool isFavorite;
  final int accessCount;

  const InvocationTitle({
    required this.id,
    required this.name,
    required this.position,
    required this.section,
    this.lastAccessedAt,
    this.isFavorite = false,
    this.accessCount = 0,
  });

  @override
  InvocationTitle withState(UserItemState state) => InvocationTitle(
    id: id,
    name: name,
    position: position,
    section: section,
    lastAccessedAt: state.lastAccessedAt,
    isFavorite: state.isFavorite,
    accessCount: state.accessCount,
  );
}
