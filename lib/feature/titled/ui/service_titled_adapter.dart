import 'package:mobile/_import.dart';

/// [TitledAdapter] que delega tudo num [TitledService]. Cada tipo só tem de
/// dizer como mostra o seu conteúdo (texto, referência, quem lê).
abstract class ServiceTitledAdapter<T extends TitledItem<T>, C> extends TitledAdapter<T, C> {
  ServiceTitledAdapter(this.service);

  final TitledService<T, C> service;

  @override
  ContentKind get kind => service.kind;

  @override
  int idOf(T item) => item.id;

  @override
  int positionOf(T item) => item.position;

  @override
  String nameOf(T item) => item.name;

  @override
  bool isFavorite(T item) => item.isFavorite;

  @override
  String sectionNameOf(T item) => item.section.name;

  @override
  Future<Result<List<T>>> findBySection(Section section) => service.findBySection(section);

  @override
  Future<Result<List<T>>> findFavourites(Section section) => service.findFavouritesBySection(section);

  @override
  Future<Result<List<T>>> search(String query, Section section) => service.search(query, section);

  @override
  Future<Result<List<T>>> findRecent(Section section, {int limit = 10}) =>
      service.findLastAccessedBySection(section, limit: limit);

  @override
  Future<Result<List<T>>> findMostAccessed(Section section, {int limit = 10}) =>
      service.findMostAccessedBySection(section, limit: limit);

  @override
  Future<Result<T?>> findNext(T current) => service.findNext(current);

  @override
  Future<Result<T?>> findPrevious(T current) => service.findPrevious(current);

  @override
  Future<Result<List<C>>> findContents(T item) => service.findContents(item);

  @override
  Future<Result<C>> findFirstContent(T item) => service.findFirstContent(item);

  @override
  Future<int> countBySection(Section section) => service.countBySection(section);

  @override
  Future<void> recordAccess(T item) => service.updateLastAccessed(item.id);

  @override
  Future<bool> toggleFavorite(T item) => service.toggleFavorite(item.id);
}
