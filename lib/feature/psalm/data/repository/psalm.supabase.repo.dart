import 'package:mobile/_import.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PsalmSupabaseRepo implements IPsalmRepo {
  PsalmSupabaseRepo({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _titles = 'tb_psalms_title';
  static const _contents = 'tb_psalms_content';

  Future<Result<R>> _run<R>(Future<R> Function() body) async {
    try {
      return Result.ok(await body());
    } catch (e) {
      return Result.error(Exception(e.toString()));
    }
  }

  List<PsalmsTitle> _map(List<Map<String, dynamic>> rows, Section section) =>
      rows.map((r) => PsalmsMapper.toMapper(r, section)).toList();

  @override
  Future<Result<List<PsalmsTitle>>> findBySection(Section section) => _run(() async {
        final rows = await _client.from(_titles).select().eq('section_id', section.id).order('position');
        return _map(rows, section);
      });

  @override
  Future<Result<List<PsalmsTitle>>> findByIds(Section section, List<int> ids) => _run(() async {
        if (ids.isEmpty) return <PsalmsTitle>[];
        final rows = await _client
            .from(_titles)
            .select()
            .eq('section_id', section.id)
            .inFilter('id', ids)
            .order('position');
        return _map(rows, section);
      });

  @override
  Future<Result<List<PsalmsTitle>>> search(String search, Section section) => _run(() async {
        final like = '%${search.trim().replaceAll(RegExp(r'[,()]'), ' ')}%';
        final matches = await _client.from(_contents).select('psalms_title_id').ilike('content', like);
        final ids = matches.map((r) => r['psalms_title_id'] as int).toSet().toList();
        final query = _client.from(_titles).select().eq('section_id', section.id);
        final rows = ids.isEmpty
            ? await query.ilike('name', like).order('position')
            : await query.or('name.ilike.$like,id.in.(${ids.join(',')})').order('position');
        return _map(rows, section);
      });

  Future<Result<PsalmsTitle?>> _neighbour(PsalmsTitle current, {required bool next}) => _run(() async {
        final base = _client.from(_titles).select().eq('section_id', current.section.id);
        final rows = next
            ? await base.gt('position', current.position).order('position').limit(1)
            : await base.lt('position', current.position).order('position', ascending: false).limit(1);
        return rows.isEmpty ? null : PsalmsMapper.toMapper(rows.first, current.section);
      });

  @override
  Future<Result<PsalmsTitle?>> findNext(PsalmsTitle current) => _neighbour(current, next: true);

  @override
  Future<Result<PsalmsTitle?>> findPrevious(PsalmsTitle current) => _neighbour(current, next: false);

  @override
  Future<Result<List<PsalmsContent>>> findContents(PsalmsTitle title) => _run(() async {
        final rows = await _client.from(_contents).select().eq('psalms_title_id', title.id).order('position');
        return rows.map((r) => PsalmsContentMapper.toMapper(r, title)).toList();
      });

  @override
  Future<Result<PsalmsContent>> findFirstContent(PsalmsTitle title) async {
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
