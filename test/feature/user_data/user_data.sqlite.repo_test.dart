import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/_import.dart';
import 'package:mobile/config/database/legacy_user_data.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/database_helper.dart';

void main() {
  late UserDataSqliteRepo repo;

  setUp(() async {
    await setUpTestDatabases();
    repo = UserDataSqliteRepo();
  });

  test('toggleFavorite alterna e devolve o novo valor', () async {
    expect(await repo.toggleFavorite(ContentKind.hymn, 3), isTrue);
    expect(await repo.favoriteIds(ContentKind.hymn), [3]);
    expect(await repo.toggleFavorite(ContentKind.hymn, 3), isFalse);
    expect(await repo.favoriteIds(ContentKind.hymn), isEmpty);
  });

  test('favoritos são separados por tipo', () async {
    await repo.toggleFavorite(ContentKind.hymn, 1);
    await repo.toggleFavorite(ContentKind.psalm, 1);
    expect(await repo.favoriteIds(ContentKind.hymn), [1]);
    expect(await repo.favoriteIds(ContentKind.invocation), isEmpty);
    expect(await repo.favoriteIds(ContentKind.psalm), [1]);
  });

  test('recordAccess conta acessos e ordena por data e por contagem', () async {
    await repo.recordAccess(ContentKind.litany, 1);
    await repo.recordAccess(ContentKind.litany, 2);
    await repo.recordAccess(ContentKind.litany, 2);
    await repo.recordAccess(ContentKind.litany, 2);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await repo.recordAccess(ContentKind.litany, 1);

    expect(await repo.recentIds(ContentKind.litany), [1, 2]);
    expect(await repo.mostAccessedIds(ContentKind.litany), [2, 1]);

    final states = await repo.statesFor(ContentKind.litany, [1, 2, 9]);
    expect(states[1]!.accessCount, 2);
    expect(states[2]!.accessCount, 3);
    expect(states[1]!.lastAccessedAt, isNotNull);
    expect(states.containsKey(9), isFalse);
  });

  test('acesso não altera o favorito e vice-versa', () async {
    await repo.toggleFavorite(ContentKind.invocation, 4);
    await repo.recordAccess(ContentKind.invocation, 4);
    final s = (await repo.statesFor(ContentKind.invocation, [4]))[4]!;
    expect(s.isFavorite, isTrue);
    expect(s.accessCount, 1);
  });

  test('preferências', () async {
    expect(await repo.getPref('section_code'), isNull);
    await repo.setPref('section_code', 'um');
    await repo.setPref('section_code', 'pt');
    expect(await repo.getPref('section_code'), 'pt');
  });

  test('importa favoritos e acessos de uma base antiga uma única vez', () async {
    final dbs = await setUpTestDatabases();
    final dir = await Directory.systemTemp.createTemp('ieca');
    final legacyPath = p.join(dir.path, 'legacy.db');
    final legacy = await databaseFactoryFfi.openDatabase(legacyPath);
    for (final t in (await dbs.content.rawQuery(
      "SELECT sql FROM sqlite_master WHERE type='table' AND name LIKE 'tb_%'",
    ))) {
      await legacy.execute(t['sql'] as String);
    }
    await legacy.insert('tb_sections', {'id': 2, 'code': 'um', 'name': 'Umbundu', 'is_active': 1});
    await legacy.insert('tb_hymns_number', {
      'id': 5,
      'num': 5,
      'code': 'H5',
      'label': 'x',
      'hymns_group_id': 1,
      'is_favorite': 1,
      'access_count': 3,
      'last_accessed_at': 1000,
    });
    await legacy.insert('tb_psalms_title', {'id': 2, 'name': 'y', 'position': 2, 'section_id': 1, 'access_count': 1});
    await legacy.close();

    await LegacyUserData.importFrom(legacyPath, dbs.user);
    final repo = UserDataSqliteRepo();
    expect(await repo.favoriteIds(ContentKind.hymn), [5]);
    expect((await repo.statesFor(ContentKind.hymn, [5]))[5]!.accessCount, 3);
    expect(await repo.mostAccessedIds(ContentKind.psalm), [2]);
    expect(await repo.getPref('section_code'), 'um');

    // Segunda vez não volta a importar.
    await repo.toggleFavorite(ContentKind.hymn, 5);
    await LegacyUserData.importFrom(legacyPath, dbs.user);
    expect(await repo.favoriteIds(ContentKind.hymn), isEmpty);
    await dir.delete(recursive: true);
  });
}
