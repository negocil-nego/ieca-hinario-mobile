import 'package:mobile/_import.dart';

class InvocationAdapter extends TitledAdapter<InvocationTitle, InvocationContent> {
  InvocationAdapter({InvocationService? service}) : service = service ?? InvocationService();

  final InvocationService service;

  @override
  ContentKind get kind => InvocationService.kind;

  @override
  String get searchHint => 'Procurar invocação…';

  @override
  int idOf(InvocationTitle item) => item.id;

  @override
  int positionOf(InvocationTitle item) => item.position;

  @override
  String nameOf(InvocationTitle item) => item.name;

  @override
  bool isFavorite(InvocationTitle item) => item.isFavorite;

  @override
  String sectionNameOf(InvocationTitle item) => item.section.name;

  @override
  String textOf(InvocationContent content) => StringUtil.replaceContent(content.content);

  @override
  String? referenceOf(InvocationContent content) => content.books;

  @override
  Future<Result<List<InvocationTitle>>> findBySection(Section section) => service.findBySection(section);

  @override
  Future<Result<List<InvocationTitle>>> findFavourites(Section section) => service.findFavouritesBySection(section);

  @override
  Future<Result<List<InvocationTitle>>> search(String query, Section section) => service.search(query, section);

  @override
  Future<Result<List<InvocationTitle>>> findRecent(Section section, {int limit = 10}) =>
      service.findLastAccessedBySection(section, limit: limit);

  @override
  Future<Result<List<InvocationTitle>>> findMostAccessed(Section section, {int limit = 10}) =>
      service.findMostAccessedBySection(section, limit: limit);

  @override
  Future<Result<InvocationTitle?>> findNext(InvocationTitle current) => service.findNext(current);

  @override
  Future<Result<InvocationTitle?>> findPrevious(InvocationTitle current) => service.findPrevious(current);

  @override
  Future<Result<List<InvocationContent>>> findContents(InvocationTitle item) => service.findContents(item);

  @override
  Future<Result<InvocationContent>> findFirstContent(InvocationTitle item) => service.findFirstContent(item);

  @override
  Future<int> countBySection(Section section) => service.countBySection(section);

  @override
  Future<void> recordAccess(InvocationTitle item) => service.updateLastAccessed(item.id);

  @override
  Future<bool> toggleFavorite(InvocationTitle item) => service.toggleFavorite(item.id);
}
