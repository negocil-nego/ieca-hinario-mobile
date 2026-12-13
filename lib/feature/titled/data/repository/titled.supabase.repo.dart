import 'package:mobile/_import.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Implementação Supabase partilhada por litanias, salmos e invocações.
///
/// Atenção: no supabase-dart, `order()` sem `ascending` ordena do maior para o
/// menor. Indica sempre `ascending: true`.
class TitledSupabaseRepo<T extends TitledItem<T>, C> implements ITitledRepo<T, C> {
  TitledSupabaseRepo(this.tables, {SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

  final TitledTables<T, C> tables;
  final SupabaseClient _client;

  Future<Result<R>> _guard<R>(Future<R> Function() body) => Result.guard(body, label: tables.titles);

  List<T> _map(List<Map<String, dynamic>> rows, Section section) => rows.map((r) => tables.title(r, section)).toList();

  @override
  Future<Result<List<T>>> findBySection(Section section) => _guard(() async {
    final rows = await _client
        .from(tables.titles)
        .select()
        .eq('section_id', section.id)
        .order('position', ascending: true);
    return _map(rows, section);
  });

  @override
  Future<Result<List<T>>> findByIds(Section section, List<int> ids) => _guard(() async {
    if (ids.isEmpty) return <T>[];
    final rows = await _client
        .from(tables.titles)
        .select()
        .eq('section_id', section.id)
        .inFilter('id', ids)
        .order('position', ascending: true);
    return _map(rows, section);
  });

  @override
  Future<Result<List<T>>> search(String search, Section section) => _guard(() async {
    // Vírgulas e parênteses partiriam o filtro `or(...)` do PostgREST.
    final like = '%${search.trim().replaceAll(RegExp('[,()]'), ' ')}%';
    final matches = await _client.from(tables.contents).select(tables.foreignKey).ilike('content', like);
    final ids = matches.map((r) => r[tables.foreignKey] as int).toSet().toList();
    final query = _client.from(tables.titles).select().eq('section_id', section.id);
    final rows = ids.isEmpty
        ? await query.ilike('name', like).order('position', ascending: true)
        : await query.or('name.ilike.$like,id.in.(${ids.join(',')})').order('position', ascending: true);
    return _map(rows, section);
  });

  Future<Result<T?>> _neighbour(T current, {required bool next}) => _guard(() async {
    final base = _client.from(tables.titles).select().eq('section_id', current.section.id);
    final rows = next
        ? await base.gt('position', current.position).order('position', ascending: true).limit(1)
        : await base.lt('position', current.position).order('position', ascending: false).limit(1);
    return rows.isEmpty ? null : tables.title(rows.first, current.section);
  });

  @override
  Future<Result<T?>> findNext(T current) => _neighbour(current, next: true);

  @override
  Future<Result<T?>> findPrevious(T current) => _neighbour(current, next: false);

  @override
  Future<Result<List<C>>> findContents(T title) => _guard(() async {
    final rows = await _client
        .from(tables.contents)
        .select()
        .eq(tables.foreignKey, title.id)
        .order(tables.contentOrder, ascending: true);
    return rows.map((r) => tables.content(r, title)).toList();
  });

  @override
  Future<Result<C>> findFirstContent(T title) async => firstOrError(await findContents(title));

  @override
  Future<int> countBySection(Section section) async {
    final result = await _guard(() async {
      final res = await _client.from(tables.titles).select('id').eq('section_id', section.id).count(CountOption.exact);
      return res.count;
    });
    return result.when(ok: (n) => n, error: (_) => 0);
  }
}
