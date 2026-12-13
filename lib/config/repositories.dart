import 'package:mobile/_import.dart';

/// Escolhe a implementação dos repositórios de conteúdo conforme `DATA_SOURCE`.
/// Favoritos, histórico e preferências usam sempre [UserDataSqliteRepo].
final class Repositories {
  Repositories._();

  static bool get _remote => AppEnv.isSupabase;

  static ISectionRepo section() => _remote ? SectionSupabaseRepo() : SectionSqliteRepo();
  static IHymnGroupRepo hymnGroup() => _remote ? HymnGroupSupabaseRepo() : HymnGroupSqliteRepo();
  static IHymnNumberRepo hymnNumber() => _remote ? HymnNumberSupabaseRepo() : HymnNumberSqliteRepo();
  static IHymnContentRepo hymnContent() => _remote ? HymnContentSupabaseRepo() : HymnContentSqliteRepo();
  static IInvocationRepo invocation() => _remote ? InvocationSupabaseRepo() : InvocationSqliteRepo();
  static ILitanyRepo litany() => _remote ? LitanySupabaseRepo() : LitanySqliteRepo();
  static IPsalmRepo psalm() => _remote ? PsalmSupabaseRepo() : PsalmSqliteRepo();
}
