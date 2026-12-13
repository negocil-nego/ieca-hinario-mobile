import 'package:mobile/_import.dart';

class LitanyAdapter extends TitledAdapter<LitanyTitle, LitanyContent> {
  LitanyAdapter({LitanyService? service}) : service = service ?? LitanyService();

  final LitanyService service;

  @override
  ContentKind get kind => LitanyService.kind;

  @override
  String get searchHint => 'Procurar litania…';

  @override
  int idOf(LitanyTitle item) => item.id;

  @override
  int positionOf(LitanyTitle item) => item.position;

  @override
  String nameOf(LitanyTitle item) => item.name;

  @override
  bool isFavorite(LitanyTitle item) => item.isFavorite;

  @override
  String sectionNameOf(LitanyTitle item) => item.section.name;

  @override
  String textOf(LitanyContent content) => StringUtil.replaceContent(content.content);

  @override
  String? referenceOf(LitanyContent content) => content.books;

  @override
  String? personOf(LitanyContent content) => content.person;

  @override
  bool emphasize(LitanyContent content) => content.person != 'DIRECTOR';

  @override
  Future<Result<List<LitanyTitle>>> findBySection(Section section) => service.findBySection(section);

  @override
  Future<Result<List<LitanyTitle>>> findFavourites(Section section) => service.findFavouritesBySection(section);

  @override
  Future<Result<List<LitanyTitle>>> search(String query, Section section) => service.search(query, section);

  @override
  Future<Result<List<LitanyTitle>>> findRecent(Section section, {int limit = 10}) =>
      service.findLastAccessedBySection(section, limit: limit);

  @override
  Future<Result<List<LitanyTitle>>> findMostAccessed(Section section, {int limit = 10}) =>
      service.findMostAccessedBySection(section, limit: limit);

  @override
  Future<Result<LitanyTitle?>> findNext(LitanyTitle current) => service.findNext(current);

  @override
  Future<Result<LitanyTitle?>> findPrevious(LitanyTitle current) => service.findPrevious(current);

  @override
  Future<Result<List<LitanyContent>>> findContents(LitanyTitle item) => service.findContents(item);

  @override
  Future<Result<LitanyContent>> findFirstContent(LitanyTitle item) => service.findFirstContent(item);

  @override
  Future<int> countBySection(Section section) => service.countBySection(section);

  @override
  Future<void> recordAccess(LitanyTitle item) => service.updateLastAccessed(item.id);

  @override
  Future<bool> toggleFavorite(LitanyTitle item) => service.toggleFavorite(item.id);
}
