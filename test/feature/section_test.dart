import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/_import.dart';

import '../helpers/database_helper.dart';

void main() {
  setUp(setUpTestDatabases);

  test('secção padrão é Português e a escolha fica guardada', () async {
    final service = SectionService(repo: const SectionSqliteRepo());
    final first = (await service.findDefault()).when(ok: (s) => s, error: (e) => fail('$e'));
    expect(first.code, 'pt');

    await service.updateDefault(um);
    final saved = (await service.findDefault()).when(ok: (s) => s, error: (e) => fail('$e'));
    expect(saved.code, 'um');
  });

  test('findByCode ignora maiúsculas', () async {
    final service = SectionService(repo: const SectionSqliteRepo());
    final s = (await service.findByCode('PT')).when(ok: (s) => s, error: (e) => fail('$e'));
    expect(s.id, 1);
    expect((await service.findByCode('xx')).when(ok: (_) => false, error: (_) => true), isTrue);
  });

  test('o provider carrega e muda a secção', () async {
    final provider = SectionProvider(service: SectionService(repo: const SectionSqliteRepo()));
    await provider.load();
    expect(provider.section.code, 'pt');
    var notified = 0;
    provider.addListener(() => notified++);
    await provider.select(um);
    expect(provider.section.code, 'um');
    expect(notified, 1);
  });

  test('sem DATA_SOURCE a app usa SQLite', () {
    expect(AppEnv.dataSource, DataSourceType.sqlite);
    expect(Repositories.hymnNumber(), isA<HymnNumberSqliteRepo>());
    expect(Repositories.section(), isA<SectionSqliteRepo>());
  });
}
