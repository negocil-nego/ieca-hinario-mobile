import 'package:mobile/_import.dart';

/// Dados do utilizador: favoritos, histórico e preferências.
abstract class IUserDataRepo {
  Future<Map<int, UserItemState>> statesFor(ContentKind kind, Iterable<int> ids);
  Future<List<int>> favoriteIds(ContentKind kind);

  /// Ids por ordem do acesso mais recente.
  Future<List<int>> recentIds(ContentKind kind);

  /// Ids por número de acessos, do maior para o menor.
  Future<List<int>> mostAccessedIds(ContentKind kind);

  /// Inverte o favorito e devolve o novo valor.
  Future<bool> toggleFavorite(ContentKind kind, int id);
  Future<void> recordAccess(ContentKind kind, int id);
  Future<String?> getPref(String key);
  Future<void> setPref(String key, String value);
}
