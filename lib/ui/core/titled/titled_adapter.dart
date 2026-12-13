import 'package:mobile/_import.dart';

/// Liga o ecrã genérico de "título + conteúdo" a Invocações, Litanias e Salmos.
abstract class TitledAdapter<T, C> {
  ContentKind get kind;

  String get searchHint;

  int idOf(T item);
  int positionOf(T item);
  String nameOf(T item);
  bool isFavorite(T item);
  String sectionNameOf(T item);

  String textOf(C content);
  String? referenceOf(C content) => null;
  String? personOf(C content) => null;
  bool emphasize(C content) => false;

  Future<Result<List<T>>> findBySection(Section section);
  Future<Result<List<T>>> findFavourites(Section section);
  Future<Result<List<T>>> search(String query, Section section);
  Future<Result<List<T>>> findRecent(Section section, {int limit = 10});
  Future<Result<List<T>>> findMostAccessed(Section section, {int limit = 10});
  Future<Result<T?>> findNext(T current);
  Future<Result<T?>> findPrevious(T current);
  Future<Result<List<C>>> findContents(T item);
  Future<Result<C>> findFirstContent(T item);
  Future<int> countBySection(Section section);
  Future<void> recordAccess(T item);
  Future<bool> toggleFavorite(T item);

  /// Texto completo para partilhar ou copiar.
  String plainText(T item, List<C> contents) {
    final buffer = StringBuffer()
      ..writeln(nameOf(item))
      ..writeln();
    for (final c in contents) {
      final person = personOf(c);
      if (person != null && person.isNotEmpty) buffer.writeln(StringUtil.getPersonLabel(person));
      final ref = referenceOf(c);
      if (ref != null && ref.isNotEmpty) buffer.writeln(ref);
      buffer
        ..writeln(textOf(c))
        ..writeln();
    }
    return buffer.toString().trim();
  }
}
