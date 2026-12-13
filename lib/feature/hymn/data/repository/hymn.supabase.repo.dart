import 'package:flutter/foundation.dart';
import 'package:mobile/_import.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<Result<R>> _run<R>(Future<R> Function() body) => Result.guard(body, label: 'hinos (supabase)');

const _numberWithGroup = '*, tb_hymns_group!inner(id, name, beginning, finished, section_id)';

/// Converte a linha com o grupo embutido para o formato `g_*` usado pelo mapper.
HymnsNumber _mapNumber(Map<String, dynamic> row, Section section) {
  final g = Map<String, dynamic>.from(row['tb_hymns_group'] as Map);
  return HymnNumberMapper.toMapper(row, HymnGroupMapper.toMapper(g, section));
}

class HymnGroupSupabaseRepo implements IHymnGroupRepo {
  HymnGroupSupabaseRepo({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;
  final SupabaseClient _client;

  Future<Result<List<HymnsGroup>>> _byType(Section section, String type) => _run(() async {
    final rows = await _client
        .from('tb_hymns_group')
        .select()
        .eq('section_id', section.id)
        .eq('type', type)
        .order('id', ascending: true);
    return rows.map((r) => HymnGroupMapper.toMapper(r, section)).toList();
  });

  @override
  Future<Result<List<HymnsGroup>>> findBySection(Section section) => _byType(section, HymnNumberType.normal);

  @override
  Future<Result<List<HymnsGroup>>> findAdditionalBySection(Section section) =>
      _byType(section, HymnNumberType.additional);
}

class HymnNumberSupabaseRepo implements IHymnNumberRepo {
  HymnNumberSupabaseRepo({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;
  final SupabaseClient _client;

  PostgrestFilterBuilder<List<Map<String, dynamic>>> _inSection(Section section) =>
      _client.from('tb_hymns_number').select(_numberWithGroup).eq('tb_hymns_group.section_id', section.id);

  Future<Result<List<HymnsNumber>>> _byGroup(HymnsGroup group, String type) => _run(() async {
    final rows = await _client
        .from('tb_hymns_number')
        .select()
        .eq('hymns_group_id', group.id)
        .eq('type', type)
        .order('num', ascending: true);
    return rows.map((r) => HymnNumberMapper.toMapper(r, group)).toList();
  });

  @override
  Future<Result<List<HymnsNumber>>> findByHymnsGroup(HymnsGroup group) => _byGroup(group, HymnNumberType.normal);

  @override
  Future<Result<List<HymnsNumber>>> findAdditionalByGroup(HymnsGroup group) =>
      _byGroup(group, HymnNumberType.additional);

  @override
  Future<Result<List<HymnsNumber>>> findByIds(Section section, List<int> ids) => _run(() async {
    if (ids.isEmpty) return <HymnsNumber>[];
    final rows = await _inSection(section).inFilter('id', ids).order('num', ascending: true);
    return rows.map((r) => _mapNumber(r, section)).toList();
  });

  Future<Result<HymnsNumber?>> _neighbour(HymnsNumber current, {required bool next}) => _run(() async {
    final section = current.hymnsGroup.section;
    final base = _inSection(section).eq('type', HymnNumberType.normal);
    final rows = next
        ? await base.gt('num', current.num).order('num', ascending: true).limit(1)
        : await base.lt('num', current.num).order('num', ascending: false).limit(1);
    return rows.isEmpty ? null : _mapNumber(rows.first, section);
  });

  @override
  Future<Result<HymnsNumber?>> findNext(HymnsNumber current) => _neighbour(current, next: true);

  @override
  Future<Result<HymnsNumber?>> findPrevious(HymnsNumber current) => _neighbour(current, next: false);

  @override
  Future<Result<HymnsNumber?>> findByNumberAndSection(int num, Section section) => _run(() async {
    final rows = await _inSection(section).eq('num', num);
    if (rows.isEmpty) return null;
    rows.sort(
      (a, b) => (a['type'] == HymnNumberType.normal ? 0 : 1).compareTo(b['type'] == HymnNumberType.normal ? 0 : 1),
    );
    return _mapNumber(rows.first, section);
  });

  @override
  Future<int> countBySection(Section section) async {
    try {
      final res = await _client
          .from('tb_hymns_number')
          .select('id, tb_hymns_group!inner(section_id)')
          .eq('tb_hymns_group.section_id', section.id)
          .eq('type', HymnNumberType.normal)
          .count(CountOption.exact);
      return res.count;
    } on Exception catch (e) {
      debugPrint('Contagem de hinos falhou: $e');
      return 0;
    }
  }
}

class HymnContentSupabaseRepo implements IHymnContentRepo {
  HymnContentSupabaseRepo({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;
  final SupabaseClient _client;

  @override
  Future<Result<List<HymnsContent>>> findByHymnsNumber(HymnsNumber number) => _run(() async {
    final rows = await _client
        .from('tb_hymns_content')
        .select()
        .eq('hymns_number_id', number.id)
        .order('position', ascending: true);
    return rows.map((r) => HymnContentMapper.toMapper(r, number)).toList();
  });

  @override
  Future<Result<List<HymnsContent>>> search(String search, Section section) => _run(() async {
    final trimmed = search.trim();
    if (trimmed.isEmpty) return <HymnsContent>[];
    final like = '%${trimmed.replaceAll(RegExp(r'[,()]'), ' ')}%';

    // 1) Estrofes que contêm o texto.
    final byContent = await _client
        .from('tb_hymns_content')
        .select('*, tb_hymns_number!inner($_numberWithGroup)')
        .eq('tb_hymns_number.tb_hymns_group.section_id', section.id)
        .ilike('content', like)
        .order('position', ascending: true)
        .limit(300);

    final found = <int, HymnsContent>{};
    for (final row in byContent) {
      final number = _mapNumber(Map<String, dynamic>.from(row['tb_hymns_number'] as Map), section);
      found.putIfAbsent(number.id, () => HymnContentMapper.toMapper(row, number));
    }

    // 2) Hinos pelo número ou pelo título, com a primeira estrofe.
    final numFilter = int.tryParse(trimmed) != null ? 'num.eq.$trimmed,' : '';
    final numbers = await _client
        .from('tb_hymns_number')
        .select(_numberWithGroup)
        .eq('tb_hymns_group.section_id', section.id)
        .or('${numFilter}label.ilike.$like')
        .limit(50);
    final missing = [
      for (final r in numbers)
        if (!found.containsKey(r['id'])) _mapNumber(r, section),
    ];
    if (missing.isNotEmpty) {
      final contents = await _client
          .from('tb_hymns_content')
          .select()
          .inFilter('hymns_number_id', missing.map((n) => n.id).toList())
          .order('position', ascending: true);
      final byId = {for (final n in missing) n.id: n};
      for (final row in contents) {
        final number = byId[row['hymns_number_id']]!;
        found.putIfAbsent(number.id, () => HymnContentMapper.toMapper(row, number));
      }
    }

    int rank(HymnsContent c) {
      final n = c.hymnsNumber.num.toString();
      return n == trimmed ? 0 : (n.contains(trimmed) ? 1 : 2);
    }

    return found.values.toList()..sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.hymnsNumber.num.compareTo(b.hymnsNumber.num);
    });
  });
}
