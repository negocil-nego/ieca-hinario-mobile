import 'package:mobile/_import.dart';

/// Contratos de acesso ao conteúdo dos hinos (SQLite ou Supabase).
/// Favoritos e histórico ficam sempre em [IUserDataRepo].
abstract class IHymnGroupRepo {
  Future<Result<List<HymnsGroup>>> findBySection(Section section);
  Future<Result<List<HymnsGroup>>> findAdditionalBySection(Section section);
}

abstract class IHymnNumberRepo {
  Future<Result<List<HymnsNumber>>> findByHymnsGroup(HymnsGroup group);
  Future<Result<List<HymnsNumber>>> findAdditionalByGroup(HymnsGroup group);

  /// Hinos da secção com estes ids, já com o respetivo grupo.
  Future<Result<List<HymnsNumber>>> findByIds(Section section, List<int> ids);
  Future<Result<HymnsNumber?>> findNext(HymnsNumber current);
  Future<Result<HymnsNumber?>> findPrevious(HymnsNumber current);
  Future<Result<HymnsNumber?>> findByNumberAndSection(int num, Section section);
  Future<int> countBySection(Section section);
}

abstract class IHymnContentRepo {
  Future<Result<List<HymnsContent>>> findByHymnsNumber(HymnsNumber number);
  Future<Result<List<HymnsContent>>> search(String search, Section section);
}
