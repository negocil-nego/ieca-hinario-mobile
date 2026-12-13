import 'package:mobile/_import.dart';

/// Junta o conteúdo (SQLite ou Supabase) com os favoritos e o histórico locais.
class PsalmService {
  PsalmService({IPsalmRepo? repo, IUserDataRepo? userData})
      : repo = repo ?? Repositories.psalm(),
        userData = userData ?? UserDataSqliteRepo();

  static const kind = ContentKind.psalm;
  final IPsalmRepo repo;
  final IUserDataRepo userData;

  Future<Result<List<PsalmsTitle>>> _decorate(Result<List<PsalmsTitle>> result) => UserState.decorate(
        userData, kind, result, (t) => t.id, (t, s) => t.withState(s));

  Future<Result<List<PsalmsTitle>>> _byIds(Section section, List<int> ids, {int? limit}) async {
    final result = await _decorate(await repo.findByIds(section, ids));
    return result.when(ok: (list) => Result.ok(UserState.orderByIds(list, ids, (t) => t.id, limit: limit)), error: Result.error);
  }

  Future<Result<PsalmsTitle?>> _decorateOne(Result<PsalmsTitle?> result) async {
    return result.when(
      ok: (item) async {
        if (item == null) return Result.ok(null);
        final states = await userData.statesFor(kind, [item.id]);
        return Result.ok(item.withState(states[item.id] ?? UserItemState.empty));
      },
      error: (e) async => Result.error(e),
    );
  }

  Future<Result<List<PsalmsTitle>>> findBySection(Section section) async => _decorate(await repo.findBySection(section));
  Future<Result<List<PsalmsTitle>>> search(String search, Section section) async => _decorate(await repo.search(search, section));
  Future<Result<PsalmsTitle?>> findNext(PsalmsTitle current) async => _decorateOne(await repo.findNext(current));
  Future<Result<PsalmsTitle?>> findPrevious(PsalmsTitle current) async => _decorateOne(await repo.findPrevious(current));
  Future<Result<List<PsalmsContent>>> findContents(PsalmsTitle title) => repo.findContents(title);
  Future<Result<PsalmsContent>> findFirstContent(PsalmsTitle title) => repo.findFirstContent(title);
  Future<int> countBySection(Section section) => repo.countBySection(section);

  Future<Result<List<PsalmsTitle>>> findFavouritesBySection(Section section) async =>
      _decorate(await repo.findByIds(section, await userData.favoriteIds(kind)));

  Future<Result<List<PsalmsTitle>>> findLastAccessedBySection(Section section, {int limit = 10}) async =>
      _byIds(section, await userData.recentIds(kind), limit: limit);

  Future<Result<List<PsalmsTitle>>> findMostAccessedBySection(Section section, {int limit = 10}) async =>
      _byIds(section, await userData.mostAccessedIds(kind), limit: limit);

  Future<void> updateLastAccessed(int id) => userData.recordAccess(kind, id);

  /// Devolve o novo estado do favorito.
  Future<bool> toggleFavorite(int id) => userData.toggleFavorite(kind, id);
}
