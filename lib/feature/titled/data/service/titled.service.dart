import 'package:mobile/_import.dart';

/// Junta o conteúdo (SQLite ou Supabase) com os favoritos e o histórico locais.
/// Partilhado por litanias, salmos e invocações.
class TitledService<T extends TitledItem<T>, C> {
  TitledService({required this.kind, required this.repo, IUserDataRepo? userData})
    : userData = userData ?? UserDataSqliteRepo();

  final ContentKind kind;
  final ITitledRepo<T, C> repo;
  final IUserDataRepo userData;

  Future<Result<List<T>>> _decorate(Result<List<T>> result) =>
      UserState.decorate(userData, kind, result, (t) => t.id, (t, s) => t.withState(s));

  Future<Result<List<T>>> _byIds(Section section, List<int> ids, {int? limit}) async {
    final result = await _decorate(await repo.findByIds(section, ids));
    return result.when(
      ok: (list) => Result.ok(UserState.orderByIds(list, ids, (t) => t.id, limit: limit)),
      error: Result.error,
    );
  }

  Future<Result<T?>> _decorateOne(Result<T?> result) => result.when(
    ok: (item) async {
      if (item == null) return Result.ok(null);
      final states = await userData.statesFor(kind, [item.id]);
      return Result.ok(item.withState(states[item.id] ?? UserItemState.empty));
    },
    error: (e) async => Result.error(e),
  );

  Future<Result<List<T>>> findBySection(Section section) async => _decorate(await repo.findBySection(section));

  Future<Result<List<T>>> search(String search, Section section) async => _decorate(await repo.search(search, section));

  Future<Result<T?>> findNext(T current) async => _decorateOne(await repo.findNext(current));

  Future<Result<T?>> findPrevious(T current) async => _decorateOne(await repo.findPrevious(current));

  Future<Result<List<C>>> findContents(T title) => repo.findContents(title);

  Future<Result<C>> findFirstContent(T title) => repo.findFirstContent(title);

  Future<int> countBySection(Section section) => repo.countBySection(section);

  Future<Result<List<T>>> findFavouritesBySection(Section section) async =>
      _decorate(await repo.findByIds(section, await userData.favoriteIds(kind)));

  Future<Result<List<T>>> findLastAccessedBySection(Section section, {int limit = 10}) async =>
      _byIds(section, await userData.recentIds(kind), limit: limit);

  Future<Result<List<T>>> findMostAccessedBySection(Section section, {int limit = 10}) async =>
      _byIds(section, await userData.mostAccessedIds(kind), limit: limit);

  Future<void> updateLastAccessed(int id) => userData.recordAccess(kind, id);

  /// Devolve o novo estado do favorito.
  Future<bool> toggleFavorite(int id) => userData.toggleFavorite(kind, id);
}
