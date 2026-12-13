import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/_import.dart';

import '../helpers/database_helper.dart';

void main() {
  late HymnNumberService numbers;
  late HymnGroupService groups;
  late HymnContentService contents;

  setUp(() async {
    await setUpTestDatabases();
    numbers = HymnNumberService(repo: HymnNumberSqliteRepo());
    groups = HymnGroupService(repo: HymnGroupSqliteRepo(), numbers: numbers);
    contents = HymnContentService(repo: HymnContentSqliteRepo());
  });

  List<T> ok<T>(Result<List<T>> r) => r.when(ok: (v) => v, error: (e) => fail('$e'));
  T one<T>(Result<T> r) => r.when(ok: (v) => v, error: (e) => fail('$e'));

  test('grupos normais e adicionais', () async {
    expect(ok(await groups.findBySection(pt)).map((g) => g.name), ['Chamada para Adoração', 'Louvor e Adoração']);
    expect(ok(await groups.findAdditionalBySection(pt)).map((g) => g.name), ['Adicionais']);
  });

  test('números por grupo e contagem', () async {
    final g = ok(await groups.findBySection(pt)).first;
    expect(ok(await numbers.findByHymnsGroup(g)).map((n) => n.num), [1, 2, 3]);
    expect(await numbers.countBySection(pt), 5);
    expect(await numbers.countBySection(um), 1);
  });

  test('próximo/anterior atravessam grupos e ignoram adicionais', () async {
    final h3 = one(await numbers.findByNumberAndSection(3, pt))!;
    expect(h3.hymnsGroup.name, 'Chamada para Adoração');
    final h4 = one(await numbers.findNext(h3))!;
    expect(h4.num, 4);
    expect(h4.hymnsGroup.name, 'Louvor e Adoração');
    expect(one(await numbers.findPrevious(one(await numbers.findByNumberAndSection(1, pt))!)), isNull);
    expect(one(await numbers.findByNumberAndSection(1, pt))!.type, HymnNumberType.normal);
  });

  test('favoritos por secção e grupos com favoritos', () async {
    final h4 = one(await numbers.findByNumberAndSection(4, pt))!;
    final h2 = one(await numbers.findByNumberAndSection(2, pt))!;
    expect(await numbers.toggleFavorite(h4.id), isTrue);
    expect(await numbers.toggleFavorite(h2.id), isTrue);

    expect(ok(await numbers.findFavouritesBySection(pt)).map((n) => n.num), [2, 4]);
    expect(ok(await groups.findFavouriteBySection(pt)).map((g) => g.id), [1, 2]);
    final g1 = ok(await groups.findBySection(pt)).first;
    expect(ok(await numbers.findFavouritesByGroup(g1)).map((n) => n.num), [2]);
    expect(ok(await numbers.findFavouritesBySection(um)), isEmpty);
    expect(await numbers.isFavorite(h4.id), isTrue);
    expect(one(await numbers.findByNumberAndSection(4, pt))!.isFavorite, isTrue);
  });

  test('recentes e mais lidos', () async {
    await numbers.updateLastAccessed(5);
    await numbers.updateLastAccessed(5);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await numbers.updateLastAccessed(1);

    expect(ok(await numbers.findLastAccessedBySection(pt)).map((n) => n.num), [1, 5]);
    final most = ok(await numbers.findMostAccessedBySection(pt));
    expect(most.map((n) => n.num), [5, 1]);
    expect(most.first.accessCount, 2);
    expect(most.first.hymnsGroup.name, 'Louvor e Adoração');
  });

  test('estrofes por ordem, com refrão', () async {
    final h1 = one(await numbers.findByNumberAndSection(1, pt))!;
    final stanzas = ok(await contents.findByHymnNumber(h1));
    expect(stanzas.map((s) => s.isChoir), [false, true, false]);
  });

  test('pesquisa por número, título e letra', () async {
    expect(ok(await contents.search('2', pt)).first.hymnsNumber.num, 2);
    expect(ok(await contents.search('Grande', pt)).map((c) => c.hymnsNumber.num), [5]);
    expect(ok(await contents.search('adorai', pt)).map((c) => c.hymnsNumber.num), [1]);
    expect(ok(await contents.search('adorai', um)), isEmpty);
  });
}
