import 'package:mobile/_import.dart';

/// Secções (línguas) do hinário. A secção escolhida é uma preferência local.
class SectionService {
  SectionService({ISectionRepo? repo, IUserDataRepo? userData})
      : repo = repo ?? Repositories.section(),
        userData = userData ?? UserDataSqliteRepo();

  static const defaultCode = 'pt';
  static const _prefKey = 'section_code';

  final ISectionRepo repo;
  final IUserDataRepo userData;

  Future<Result<List<Section>>> findAll() => repo.findAll();

  Future<Result<Section>> findByCode(String code) async {
    final result = await repo.findAll();
    return result.when(
      ok: (list) {
        final match = list.where((s) => s.code.toLowerCase() == code.toLowerCase());
        return match.isEmpty ? Result.error(Exception('Secção "$code" não encontrada')) : Result.ok(match.first);
      },
      error: Result.error,
    );
  }

  /// Secção guardada pelo utilizador, senão Português, senão a primeira.
  Future<Result<Section>> findDefault() async {
    final result = await repo.findAll();
    final saved = await userData.getPref(_prefKey);
    return result.when(
      ok: (list) {
        if (list.isEmpty) return Result.error(Exception('Nenhuma secção encontrada'));
        for (final code in [saved, defaultCode]) {
          final match = list.where((s) => s.code.toLowerCase() == code?.toLowerCase());
          if (match.isNotEmpty) return Result.ok(match.first);
        }
        return Result.ok(list.first);
      },
      error: Result.error,
    );
  }

  Future<void> updateDefault(Section section) => userData.setPref(_prefKey, section.code);
}
