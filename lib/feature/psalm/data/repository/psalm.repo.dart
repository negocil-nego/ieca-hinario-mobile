import 'package:mobile/_import.dart';

/// Acesso ao conteúdo (SQLite ou Supabase). Favoritos e histórico ficam em [IUserDataRepo].
abstract class IPsalmRepo {
  Future<Result<List<PsalmsTitle>>> findBySection(Section section);
  Future<Result<List<PsalmsTitle>>> findByIds(Section section, List<int> ids);
  Future<Result<List<PsalmsTitle>>> search(String search, Section section);
  Future<Result<PsalmsTitle?>> findNext(PsalmsTitle current);
  Future<Result<PsalmsTitle?>> findPrevious(PsalmsTitle current);
  Future<Result<List<PsalmsContent>>> findContents(PsalmsTitle title);
  Future<Result<PsalmsContent>> findFirstContent(PsalmsTitle title);
  Future<int> countBySection(Section section);
}
