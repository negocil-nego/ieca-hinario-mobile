import 'package:mobile/_import.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LitanySupabaseRepo extends TitledSupabaseRepo<LitanyTitle, LitanyContent> {
  LitanySupabaseRepo({SupabaseClient? client}) : super(litanyTables, client: client);
}
