import 'package:mobile/_import.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SectionSupabaseRepo implements ISectionRepo {
  SectionSupabaseRepo({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;
  final SupabaseClient _client;

  @override
  Future<Result<List<Section>>> findAll() => Result.guard(label: 'secções (supabase)', () async {
    final rows = await _client.from('tb_sections').select().order('name', ascending: true);
    return rows.map(SectionMapper.toMapper).toList();
  });
}
