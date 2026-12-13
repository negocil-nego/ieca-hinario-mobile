import 'package:mobile/_import.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PsalmSupabaseRepo extends TitledSupabaseRepo<PsalmsTitle, PsalmsContent> {
  PsalmSupabaseRepo({SupabaseClient? client}) : super(psalmTables, client: client);
}
