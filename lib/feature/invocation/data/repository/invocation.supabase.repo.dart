import 'package:mobile/_import.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InvocationSupabaseRepo extends TitledSupabaseRepo<InvocationTitle, InvocationContent> {
  InvocationSupabaseRepo({SupabaseClient? client}) : super(invocationTables, client: client);
}
