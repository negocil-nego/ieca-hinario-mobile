import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/_import.dart';

import '../helpers/database_helper.dart';

/// Os três tipos "título + conteúdo" partilham o mesmo comportamento.
void main() {
  final adapters = <String, TitledAdapter<Object, Object> Function()>{
    'Invocações': () => InvocationAdapter(service: InvocationService(repo: const InvocationSqliteRepo())),
    'Litanias': () => LitanyAdapter(service: LitanyService(repo: const LitanySqliteRepo())),
    'Salmos': () => PsalmAdapter(service: PsalmService(repo: const PsalmSqliteRepo())),
  };

  for (final MapEntry(key: name, value: create) in adapters.entries) {
    group(name, () {
      late TitledAdapter<Object, Object> a;

      setUp(() async {
        await setUpTestDatabases();
        a = create();
      });

      List<T> ok<T>(Result<List<T>> r) => r.when(ok: (v) => v, error: (e) => fail('$e'));

      test('lista por secção, ordenado pela posição', () async {
        final list = ok(await a.findBySection(pt));
        expect(list.map(a.nameOf), ['Geral', 'Do Advento', 'Do Natal']);
        expect(ok(await a.findBySection(um)).map(a.nameOf), ['Ekalu']);
        expect(await a.countBySection(pt), 3);
      });

      test('pesquisa no texto e no nome, só na secção', () async {
        expect(ok(await a.search('plenitude', pt)).map(a.nameOf), ['Do Natal']);
        expect(ok(await a.search('advento', pt)).map(a.nameOf), ['Do Advento']);
        expect(ok(await a.search('plenitude', um)), isEmpty);
      });

      test('conteúdos e primeiro conteúdo', () async {
        final geral = ok(await a.findBySection(pt)).first;
        final contents = ok(await a.findContents(geral));
        expect(contents.map(a.textOf), ['O Senhor está no seu santo templo', 'Alegrei-me quando me disseram']);
        final first = (await a.findFirstContent(geral)).when(ok: (v) => v, error: (e) => fail('$e'));
        expect(a.textOf(first), 'O Senhor está no seu santo templo');
      });

      test('próximo e anterior', () async {
        final list = ok(await a.findBySection(pt));
        final next = (await a.findNext(list[0])).when(ok: (v) => v, error: (e) => fail('$e'));
        expect(a.nameOf(next!), 'Do Advento');
        final prev = (await a.findPrevious(list[0])).when(ok: (v) => v, error: (e) => fail('$e'));
        expect(prev, isNull);
        final last = (await a.findNext(list[2])).when(ok: (v) => v, error: (e) => fail('$e'));
        expect(last, isNull);
      });

      test('favoritos ficam no SQLite local e aparecem na lista', () async {
        final list = ok(await a.findBySection(pt));
        expect(await a.toggleFavorite(list[2]), isTrue);
        expect(await a.toggleFavorite(list[0]), isTrue);

        final favs = ok(await a.findFavourites(pt));
        expect(favs.map(a.nameOf), ['Geral', 'Do Natal']);
        expect(favs.every(a.isFavorite), isTrue);
        expect(ok(await a.findFavourites(um)), isEmpty);

        final again = ok(await a.findBySection(pt));
        expect(again.map(a.isFavorite), [true, false, true]);
      });

      test('recentes e mais lidos', () async {
        final list = ok(await a.findBySection(pt));
        await a.recordAccess(list[1]);
        await a.recordAccess(list[1]);
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await a.recordAccess(list[0]);

        expect(ok(await a.findRecent(pt)).map(a.nameOf), ['Geral', 'Do Advento']);
        expect(ok(await a.findMostAccessed(pt)).map(a.nameOf), ['Do Advento', 'Geral']);
        expect(ok(await a.findRecent(pt, limit: 1)).map(a.nameOf), ['Geral']);
      });

      test('texto completo para partilhar', () async {
        final geral = ok(await a.findBySection(pt)).first;
        final text = a.plainText(geral, ok(await a.findContents(geral)));
        expect(text, startsWith('Geral'));
        expect(text, contains('Alegrei-me quando me disseram'));
      });
    });
  }
}
