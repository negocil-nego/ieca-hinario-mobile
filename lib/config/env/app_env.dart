/// Origem dos dados de conteúdo (hinos, litanias, salmos, invocações).
enum DataSourceType { sqlite, supabase }

/// Configuração lida em tempo de compilação.
///
/// Os valores vêm de `--dart-define-from-file=.env` (ou `--dart-define`):
///
/// ```
/// flutter run --dart-define-from-file=.env
/// ```
///
/// Sem ficheiro, a app usa SQLite (o padrão).
final class AppEnv {
  AppEnv._();

  static const String _dataSource = String.fromEnvironment('DATA_SOURCE', defaultValue: 'sqlite');
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static const String _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Chave pública do projeto Supabase (publishable key ou a antiga anon key).
  static String get supabaseKey => _publishableKey.isNotEmpty ? _publishableKey : _anonKey;

  static DataSourceType get dataSource {
    if (_dataSource.trim().toLowerCase() != 'supabase') return DataSourceType.sqlite;
    if (supabaseUrl.isEmpty || supabaseKey.isEmpty) return DataSourceType.sqlite;
    return DataSourceType.supabase;
  }

  /// Há URL e chave do Supabase (usado também em modo SQLite para a partitura e o áudio).
  static bool get hasSupabaseCredentials => supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;

  static bool get isSupabase => dataSource == DataSourceType.supabase;
}
