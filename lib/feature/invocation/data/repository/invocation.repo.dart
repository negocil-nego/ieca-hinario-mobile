import 'package:mobile/_import.dart';

/// Acesso ao conteúdo (SQLite ou Supabase). Favoritos e histórico ficam em [IUserDataRepo].
abstract class IInvocationRepo {
  Future<Result<List<InvocationTitle>>> findBySection(Section section);
  Future<Result<List<InvocationTitle>>> findByIds(Section section, List<int> ids);
  Future<Result<List<InvocationTitle>>> search(String search, Section section);
  Future<Result<InvocationTitle?>> findNext(InvocationTitle current);
  Future<Result<InvocationTitle?>> findPrevious(InvocationTitle current);
  Future<Result<List<InvocationContent>>> findContents(InvocationTitle title);
  Future<Result<InvocationContent>> findFirstContent(InvocationTitle title);
  Future<int> countBySection(Section section);
}
