import 'package:mobile/_import.dart';

/// Junta o conteúdo (SQLite ou Supabase) com os favoritos e o histórico locais.
class InvocationService {
  InvocationService({IInvocationRepo? repo, IUserDataRepo? userData})
      : repo = repo ?? Repositories.invocation(),
        userData = userData ?? UserDataSqliteRepo();

  static const kind = ContentKind.invocation;
  final IInvocationRepo repo;
  final IUserDataRepo userData;

  Future<Result<List<InvocationTitle>>> _decorate(Result<List<InvocationTitle>> result) => UserState.decorate(
        userData, kind, result, (t) => t.id, (t, s) => t.withState(s));

  Future<Result<List<InvocationTitle>>> _byIds(Section section, List<int> ids, {int? limit}) async {
    final result = await _decorate(await repo.findByIds(section, ids));
    return result.when(ok: (list) => Result.ok(UserState.orderByIds(list, ids, (t) => t.id, limit: limit)), error: Result.error);
  }

  Future<Result<InvocationTitle?>> _decorateOne(Result<InvocationTitle?> result) async {
    return result.when(
      ok: (item) async {
        if (item == null) return Result.ok(null);
        final states = await userData.statesFor(kind, [item.id]);
        return Result.ok(item.withState(states[item.id] ?? UserItemState.empty));
      },
      error: (e) async => Result.error(e),
    );
  }

  Future<Result<List<InvocationTitle>>> findBySection(Section section) async => _decorate(await repo.findBySection(section));
  Future<Result<List<InvocationTitle>>> search(String search, Section section) async => _decorate(await repo.search(search, section));
  Future<Result<InvocationTitle?>> findNext(InvocationTitle current) async => _decorateOne(await repo.findNext(current));
  Future<Result<InvocationTitle?>> findPrevious(InvocationTitle current) async => _decorateOne(await repo.findPrevious(current));
  Future<Result<List<InvocationContent>>> findContents(InvocationTitle title) => repo.findContents(title);
  Future<Result<InvocationContent>> findFirstContent(InvocationTitle title) => repo.findFirstContent(title);
  Future<int> countBySection(Section section) => repo.countBySection(section);

  Future<Result<List<InvocationTitle>>> findFavouritesBySection(Section section) async =>
      _decorate(await repo.findByIds(section, await userData.favoriteIds(kind)));

  Future<Result<List<InvocationTitle>>> findLastAccessedBySection(Section section, {int limit = 10}) async =>
      _byIds(section, await userData.recentIds(kind), limit: limit);

  Future<Result<List<InvocationTitle>>> findMostAccessedBySection(Section section, {int limit = 10}) async =>
      _byIds(section, await userData.mostAccessedIds(kind), limit: limit);

  Future<void> updateLastAccessed(int id) => userData.recordAccess(kind, id);

  /// Devolve o novo estado do favorito.
  Future<bool> toggleFavorite(int id) => userData.toggleFavorite(kind, id);
}
