import 'package:mobile/_import.dart';

/// Acesso ao conteúdo (SQLite ou Supabase). Favoritos e histórico ficam em [IUserDataRepo].
abstract class ILitanyRepo {
  Future<Result<List<LitanyTitle>>> findBySection(Section section);
  Future<Result<List<LitanyTitle>>> findByIds(Section section, List<int> ids);
  Future<Result<List<LitanyTitle>>> search(String search, Section section);
  Future<Result<LitanyTitle?>> findNext(LitanyTitle current);
  Future<Result<LitanyTitle?>> findPrevious(LitanyTitle current);
  Future<Result<List<LitanyContent>>> findContents(LitanyTitle title);
  Future<Result<LitanyContent>> findFirstContent(LitanyTitle title);
  Future<int> countBySection(Section section);
}
