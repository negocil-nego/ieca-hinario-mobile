import 'package:mobile/_import.dart';

class PsalmAdapter extends TitledAdapter<PsalmsTitle, PsalmsContent> {
  PsalmAdapter({PsalmService? service}) : service = service ?? PsalmService();

  final PsalmService service;

  @override
  ContentKind get kind => PsalmService.kind;

  @override
  String get searchHint => 'Procurar salmo…';

  @override
  int idOf(PsalmsTitle item) => item.id;

  @override
  int positionOf(PsalmsTitle item) => item.position;

  @override
  String nameOf(PsalmsTitle item) => item.name;

  @override
  bool isFavorite(PsalmsTitle item) => item.isFavorite;

  @override
  String sectionNameOf(PsalmsTitle item) => item.section.name;

  @override
  String textOf(PsalmsContent content) => StringUtil.replaceContent(content.content);

  @override
  String? personOf(PsalmsContent content) => content.person;

  @override
  bool emphasize(PsalmsContent content) => content.person != 'DIRECTOR';

  @override
  Future<Result<List<PsalmsTitle>>> findBySection(Section section) => service.findBySection(section);

  @override
  Future<Result<List<PsalmsTitle>>> findFavourites(Section section) => service.findFavouritesBySection(section);

  @override
  Future<Result<List<PsalmsTitle>>> search(String query, Section section) => service.search(query, section);

  @override
  Future<Result<List<PsalmsTitle>>> findRecent(Section section, {int limit = 10}) =>
      service.findLastAccessedBySection(section, limit: limit);

  @override
  Future<Result<List<PsalmsTitle>>> findMostAccessed(Section section, {int limit = 10}) =>
      service.findMostAccessedBySection(section, limit: limit);

  @override
  Future<Result<PsalmsTitle?>> findNext(PsalmsTitle current) => service.findNext(current);

  @override
  Future<Result<PsalmsTitle?>> findPrevious(PsalmsTitle current) => service.findPrevious(current);

  @override
  Future<Result<List<PsalmsContent>>> findContents(PsalmsTitle item) => service.findContents(item);

  @override
  Future<Result<PsalmsContent>> findFirstContent(PsalmsTitle item) => service.findFirstContent(item);

  @override
  Future<int> countBySection(Section section) => service.countBySection(section);

  @override
  Future<void> recordAccess(PsalmsTitle item) => service.updateLastAccessed(item.id);

  @override
  Future<bool> toggleFavorite(PsalmsTitle item) => service.toggleFavorite(item.id);
}
