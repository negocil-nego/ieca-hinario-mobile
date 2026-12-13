/// Tipos de conteúdo que podem ser favoritos ou ter histórico.
enum ContentKind { hymn, invocation, litany, psalm }

/// Estado local de um item (favorito e acessos), guardado sempre em SQLite.
class UserItemState {
  final bool isFavorite;
  final DateTime? lastAccessedAt;
  final int accessCount;

  const UserItemState({this.isFavorite = false, this.lastAccessedAt, this.accessCount = 0});

  static const empty = UserItemState();
}
