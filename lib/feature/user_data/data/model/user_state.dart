import 'package:mobile/_import.dart';

/// Utilitários para aplicar o estado local (favoritos/acessos) ao conteúdo.
final class UserState {
  UserState._();

  static Future<Result<List<T>>> decorate<T>(
    IUserDataRepo repo,
    ContentKind kind,
    Result<List<T>> result,
    int Function(T) idOf,
    T Function(T, UserItemState) apply,
  ) async {
    switch (result) {
      case Ok<List<T>>(:final value):
        final states = await repo.statesFor(kind, value.map(idOf));
        return Result.ok([for (final item in value) apply(item, states[idOf(item)] ?? UserItemState.empty)]);
      case Error<List<T>>(:final error):
        return Result.error(error);
    }
  }

  /// Reordena [items] pela ordem de [ids] e corta em [limit].
  static List<T> orderByIds<T>(List<T> items, List<int> ids, int Function(T) idOf, {int? limit}) {
    final rank = {for (var i = 0; i < ids.length; i++) ids[i]: i};
    final sorted = [...items]..sort((a, b) => (rank[idOf(a)] ?? 1 << 30).compareTo(rank[idOf(b)] ?? 1 << 30));
    return limit == null ? sorted : sorted.take(limit).toList();
  }
}
