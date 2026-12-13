import 'package:mobile/_import.dart';

/// Acesso ao conteúdo "título + conteúdo" (SQLite ou Supabase).
/// Favoritos e histórico ficam em [IUserDataRepo].
abstract interface class ITitledRepo<T extends TitledItem<T>, C> {
  Future<Result<List<T>>> findBySection(Section section);
  Future<Result<List<T>>> findByIds(Section section, List<int> ids);
  Future<Result<List<T>>> search(String search, Section section);
  Future<Result<T?>> findNext(T current);
  Future<Result<T?>> findPrevious(T current);
  Future<Result<List<C>>> findContents(T title);
  Future<Result<C>> findFirstContent(T title);
  Future<int> countBySection(Section section);
}

/// Tabelas e conversões de um tipo de conteúdo. Cada tipo (litania, salmo,
/// invocação) define a sua e as duas implementações usam-na.
class TitledTables<T extends TitledItem<T>, C> {
  const TitledTables({
    required this.titles,
    required this.contents,
    required this.foreignKey,
    required this.contentOrder,
    required this.title,
    required this.content,
  });

  /// Tabela dos títulos, por exemplo `tb_litany_title`.
  final String titles;

  /// Tabela do conteúdo, por exemplo `tb_litany_content`.
  final String contents;

  /// Coluna do conteúdo que aponta para o título, por exemplo `litany_title_id`.
  final String foreignKey;

  /// Coluna que ordena o conteúdo de um título (`id` ou `position`).
  final String contentOrder;

  final T Function(Map<String, Object?> row, Section section) title;
  final C Function(Map<String, Object?> row, T title) content;
}

/// Primeiro elemento da lista, ou erro quando está vazia.
Result<C> firstOrError<C>(Result<List<C>> result) => result.when(
  ok: (list) => list.isEmpty ? Result.error(Exception('Sem conteúdo')) : Result.ok(list.first),
  error: Result.error,
);
