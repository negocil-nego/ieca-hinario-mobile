import 'package:mobile/_import.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SectionSupabaseRepo implements ISectionRepo {
  SectionSupabaseRepo({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;
  final SupabaseClient _client;

  @override
  Future<Result<List<Section>>> findAll() async {
    try {
      final rows = await _client.from('tb_sections').select().order('name');
      return Result.ok(rows.map(SectionMapper.toMapper).toList());
    } catch (e) {
      return Result.error(Exception(e.toString()));
    }
  }
}
