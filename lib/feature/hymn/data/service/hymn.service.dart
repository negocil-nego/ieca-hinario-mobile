import 'package:mobile/_import.dart';

const _kind = ContentKind.hymn;

class HymnGroupService {
  HymnGroupService({IHymnGroupRepo? repo, HymnNumberService? numbers})
    : repo = repo ?? Repositories.hymnGroup(),
      numbers = numbers ?? HymnNumberService();

  final IHymnGroupRepo repo;
  final HymnNumberService numbers;

  Future<Result<List<HymnsGroup>>> findBySection(Section section) => repo.findBySection(section);
  Future<Result<List<HymnsGroup>>> findAdditionalBySection(Section section) => repo.findAdditionalBySection(section);

  /// Grupos que têm pelo menos um hino favorito.
  Future<Result<List<HymnsGroup>>> findFavouriteBySection(Section section) async {
    final result = await numbers.findFavouritesBySection(section);
    return result.when(
      ok: (list) {
        final groups = <int, HymnsGroup>{for (final n in list) n.hymnsGroup.id: n.hymnsGroup};
        return Result.ok(groups.values.toList()..sort((a, b) => a.id.compareTo(b.id)));
      },
      error: Result.error,
    );
  }
}

/// Junta os hinos (SQLite ou Supabase) com os favoritos e o histórico locais.
class HymnNumberService {
  HymnNumberService({IHymnNumberRepo? repo, IUserDataRepo? userData})
    : repo = repo ?? Repositories.hymnNumber(),
      userData = userData ?? UserDataSqliteRepo();

  final IHymnNumberRepo repo;
  final IUserDataRepo userData;

  Future<Result<List<HymnsNumber>>> _decorate(Result<List<HymnsNumber>> result) =>
      UserState.decorate(userData, _kind, result, (n) => n.id, (n, s) => n.withState(s));

  Future<Result<HymnsNumber?>> _decorateOne(Result<HymnsNumber?> result) async {
    switch (result) {
      case Ok(value: final item?):
        final states = await userData.statesFor(_kind, [item.id]);
        return Result.ok(item.withState(states[item.id] ?? UserItemState.empty));
      case Ok():
        return Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  Future<Result<List<HymnsNumber>>> _byIds(Section section, List<int> ids, {int? limit}) async {
    final result = await _decorate(await repo.findByIds(section, ids));
    return result.when(
      ok: (list) => Result.ok(UserState.orderByIds(list, ids, (n) => n.id, limit: limit)),
      error: Result.error,
    );
  }

  Future<int> countBySection(Section section) => repo.countBySection(section);

  Future<Result<List<HymnsNumber>>> findByHymnsGroup(HymnsGroup group) async =>
      _decorate(await repo.findByHymnsGroup(group));

  Future<Result<List<HymnsNumber>>> findAdditionalByGroup(HymnsGroup group) async =>
      _decorate(await repo.findAdditionalByGroup(group));

  Future<Result<List<HymnsNumber>>> findFavouritesByGroup(HymnsGroup group) async {
    final result = await findByHymnsGroup(group);
    return result.when(ok: (list) => Result.ok(list.where((n) => n.isFavorite).toList()), error: Result.error);
  }

  Future<Result<List<HymnsNumber>>> findFavouritesBySection(Section section) async =>
      _decorate(await repo.findByIds(section, await userData.favoriteIds(_kind)));

  Future<Result<List<HymnsNumber>>> findLastAccessedBySection(Section section, {int limit = 10}) async =>
      _byIds(section, await userData.recentIds(_kind), limit: limit);

  Future<Result<List<HymnsNumber>>> findMostAccessedBySection(Section section, {int limit = 10}) async =>
      _byIds(section, await userData.mostAccessedIds(_kind), limit: limit);

  Future<Result<HymnsNumber?>> findNext(HymnsNumber current) async => _decorateOne(await repo.findNext(current));
  Future<Result<HymnsNumber?>> findPrevious(HymnsNumber current) async =>
      _decorateOne(await repo.findPrevious(current));
  Future<Result<HymnsNumber?>> findByNumberAndSection(int num, Section section) async =>
      _decorateOne(await repo.findByNumberAndSection(num, section));

  Future<void> updateLastAccessed(int id) => userData.recordAccess(_kind, id);

  Future<bool> isFavorite(int id) async => (await userData.statesFor(_kind, [id]))[id]?.isFavorite ?? false;

  /// Devolve o novo estado do favorito.
  Future<bool> toggleFavorite(int id) => userData.toggleFavorite(_kind, id);
}

class HymnContentService {
  HymnContentService({IHymnContentRepo? repo}) : repo = repo ?? Repositories.hymnContent();

  final IHymnContentRepo repo;

  Future<Result<List<HymnsContent>>> findByHymnNumber(HymnsNumber number) => repo.findByHymnsNumber(number);
  Future<Result<List<HymnsContent>>> search(String search, Section section) => repo.search(search, section);
}
