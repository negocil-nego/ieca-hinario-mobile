import 'package:mobile/_import.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InvocationSupabaseRepo implements IInvocationRepo {
  InvocationSupabaseRepo({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _titles = 'tb_invocation_title';
  static const _contents = 'tb_invocation_content';

  Future<Result<R>> _run<R>(Future<R> Function() body) async {
    try {
      return Result.ok(await body());
    } catch (e) {
      return Result.error(Exception(e.toString()));
    }
  }

  List<InvocationTitle> _map(List<Map<String, dynamic>> rows, Section section) =>
      rows.map((r) => InvocationMapper.toMapper(r, section)).toList();

  @override
  Future<Result<List<InvocationTitle>>> findBySection(Section section) => _run(() async {
        final rows = await _client.from(_titles).select().eq('section_id', section.id).order('position');
        return _map(rows, section);
      });

  @override
  Future<Result<List<InvocationTitle>>> findByIds(Section section, List<int> ids) => _run(() async {
        if (ids.isEmpty) return <InvocationTitle>[];
        final rows = await _client
            .from(_titles)
            .select()
            .eq('section_id', section.id)
            .inFilter('id', ids)
            .order('position');
        return _map(rows, section);
      });

  @override
  Future<Result<List<InvocationTitle>>> search(String search, Section section) => _run(() async {
        final like = '%${search.trim().replaceAll(RegExp(r'[,()]'), ' ')}%';
        final matches = await _client.from(_contents).select('invocation_title_id').ilike('content', like);
        final ids = matches.map((r) => r['invocation_title_id'] as int).toSet().toList();
        final query = _client.from(_titles).select().eq('section_id', section.id);
        final rows = ids.isEmpty
            ? await query.ilike('name', like).order('position')
            : await query.or('name.ilike.$like,id.in.(${ids.join(',')})').order('position');
        return _map(rows, section);
      });

  Future<Result<InvocationTitle?>> _neighbour(InvocationTitle current, {required bool next}) => _run(() async {
        final base = _client.from(_titles).select().eq('section_id', current.section.id);
        final rows = next
            ? await base.gt('position', current.position).order('position').limit(1)
            : await base.lt('position', current.position).order('position', ascending: false).limit(1);
        return rows.isEmpty ? null : InvocationMapper.toMapper(rows.first, current.section);
      });

  @override
  Future<Result<InvocationTitle?>> findNext(InvocationTitle current) => _neighbour(current, next: true);

  @override
  Future<Result<InvocationTitle?>> findPrevious(InvocationTitle current) => _neighbour(current, next: false);

  @override
  Future<Result<List<InvocationContent>>> findContents(InvocationTitle title) => _run(() async {
        final rows = await _client.from(_contents).select().eq('invocation_title_id', title.id).order('position');
        return rows.map((r) => InvocationContentMapper.toMapper(r, title)).toList();
      });

  @override
  Future<Result<InvocationContent>> findFirstContent(InvocationTitle title) async {
    final result = await findContents(title);
    return result.when(
      ok: (list) => list.isEmpty ? Result.error(Exception('Sem conteúdo')) : Result.ok(list.first),
      error: Result.error,
    );
  }

  @override
  Future<int> countBySection(Section section) async {
    try {
      final res = await _client.from(_titles).select('id').eq('section_id', section.id).count(CountOption.exact);
      return res.count;
    } catch (_) {
      return 0;
    }
  }
}
