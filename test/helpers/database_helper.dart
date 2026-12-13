import 'dart:io';

import 'package:mobile/_import.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Cria bases em memória: conteúdo com o esquema real de `assets/db/app.db`
/// (e um conjunto pequeno de dados) e uma base de utilizador vazia.
Future<({Database content, Database user})> setUpTestDatabases() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final content = await databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );
  await _copySchema(content);
  await _seed(content);

  final user = await databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );

  ContentDatabase.useForTesting(content);
  await UserDatabase.useForTesting(user);
  return (content: content, user: user);
}

Future<void> _copySchema(Database target) async {
  final asset = File('assets/db/app.db');
  final source = await databaseFactoryFfi.openDatabase(
    asset.absolute.path,
    options: OpenDatabaseOptions(readOnly: true, singleInstance: false),
  );
  final tables = await source.rawQuery(
    "SELECT sql FROM sqlite_master WHERE type = 'table' AND name LIKE 'tb_%' AND sql IS NOT NULL",
  );
  await source.close();
  for (final t in tables) {
    await target.execute(t['sql'] as String);
  }
}

Future<void> _seed(Database db) async {
  final batch = db.batch();
  batch.insert('tb_sections', {'id': 1, 'code': 'pt', 'name': 'Português', 'is_active': 1});
  batch.insert('tb_sections', {'id': 2, 'code': 'um', 'name': 'Umbundu', 'is_active': 0});

  for (final g in [
    {'id': 1, 'name': 'Chamada para Adoração', 'beginning': 1, 'finished': 3, 'type': 'NORMAL', 'section_id': 1},
    {'id': 2, 'name': 'Louvor e Adoração', 'beginning': 4, 'finished': 5, 'type': 'NORMAL', 'section_id': 1},
    {'id': 3, 'name': 'Adicionais', 'beginning': 1, 'finished': 1, 'type': 'ADICIONAL', 'section_id': 1},
    {'id': 4, 'name': 'Ovisungo', 'beginning': 1, 'finished': 1, 'type': 'NORMAL', 'section_id': 2},
  ]) {
    batch.insert('tb_hymns_group', g);
  }
  for (final n in [
    {'id': 1, 'num': 1, 'code': 'H1', 'label': 'Silêncio! Silêncio', 'type': 'NORMAL', 'hymns_group_id': 1},
    {'id': 2, 'num': 2, 'code': 'H2', 'label': 'Santo, santo', 'type': 'NORMAL', 'hymns_group_id': 1},
    {'id': 3, 'num': 3, 'code': 'H3', 'label': 'Vinde, cristãos', 'type': 'NORMAL', 'hymns_group_id': 1},
    {'id': 4, 'num': 4, 'code': 'H4', 'label': 'Louvai ao Senhor', 'type': 'NORMAL', 'hymns_group_id': 2},
    {'id': 5, 'num': 5, 'code': 'H5', 'label': 'Grande és Tu', 'type': 'NORMAL', 'hymns_group_id': 2},
    {'id': 6, 'num': 1, 'code': 'A1', 'label': 'Adicional um', 'type': 'ADICIONAL', 'hymns_group_id': 3},
    {'id': 7, 'num': 1, 'code': 'U1', 'label': 'Ndi Suku', 'type': 'NORMAL', 'hymns_group_id': 4},
  ]) {
    batch.insert('tb_hymns_number', n);
  }
  for (final c in [
    {
      'id': 1,
      'position': 1,
      'content': 'Silêncio! Silêncio,\\nAdorai a Deus.',
      'type_stanza': 'VERSE',
      'lang': 'pt',
      'hymns_number_id': 1,
    },
    {
      'id': 2,
      'position': 2,
      'content': 'Oh vinde adorai a Deus',
      'type_stanza': 'CHOIR',
      'lang': 'pt',
      'hymns_number_id': 1,
    },
    {'id': 3, 'position': 3, 'content': 'A hora de Oração', 'type_stanza': 'VERSE', 'lang': 'pt', 'hymns_number_id': 1},
    {
      'id': 4,
      'position': 1,
      'content': 'Santo, santo, santo',
      'type_stanza': 'VERSE',
      'lang': 'pt',
      'hymns_number_id': 2,
    },
    {
      'id': 5,
      'position': 1,
      'content': 'Vinde, cristãos, cantai',
      'type_stanza': 'VERSE',
      'lang': 'pt',
      'hymns_number_id': 3,
    },
    {'id': 6, 'position': 1, 'content': 'Louvai ao Senhor', 'type_stanza': 'VERSE', 'lang': 'pt', 'hymns_number_id': 4},
    {'id': 7, 'position': 1, 'content': 'Grande és Tu', 'type_stanza': 'VERSE', 'lang': 'pt', 'hymns_number_id': 5},
    {'id': 8, 'position': 1, 'content': 'Ndi Suku', 'type_stanza': 'VERSE', 'lang': 'um', 'hymns_number_id': 7},
  ]) {
    batch.insert('tb_hymns_content', c);
  }

  for (final (table, contentTable, fk) in [
    ('tb_invocation_title', 'tb_invocation_content', 'invocation_title_id'),
    ('tb_litany_title', 'tb_litany_content', 'litany_title_id'),
    ('tb_psalms_title', 'tb_psalms_content', 'psalms_title_id'),
  ]) {
    batch.insert(table, {'id': 1, 'name': 'Geral', 'position': 1, 'section_id': 1});
    batch.insert(table, {'id': 2, 'name': 'Do Advento', 'position': 2, 'section_id': 1});
    batch.insert(table, {'id': 3, 'name': 'Do Natal', 'position': 3, 'section_id': 1});
    batch.insert(table, {'id': 4, 'name': 'Ekalu', 'position': 1, 'section_id': 2});
    var id = 1;
    for (final (title, text) in [
      (1, 'O Senhor está no seu santo templo'),
      (1, 'Alegrei-me quando me disseram'),
      (2, 'Porque o mesmo Senhor descerá do céu'),
      (3, 'Mas, vindo a plenitude dos tempos'),
      (4, 'Suku wa sola'),
    ]) {
      final row = <String, Object?>{'id': id, fk: title, 'content': text};
      if (contentTable == 'tb_invocation_content') {
        row.addAll({'position': id, 'books': id == 1 ? 'Habacuque 2:20' : null});
      } else if (contentTable == 'tb_litany_content') {
        row.addAll({'person': id.isOdd ? 'DIRECTOR' : 'CONGREGATION', 'books': null});
      } else {
        row.addAll({'position': id, 'person': id.isOdd ? 'DIRECTOR' : 'CONGREGATION'});
      }
      batch.insert(contentTable, row);
      id++;
    }
  }
  await batch.commit(noResult: true);
}

const pt = Section(id: 1, code: 'pt', name: 'Português', isActive: 1);
const um = Section(id: 2, code: 'um', name: 'Umbundu');
