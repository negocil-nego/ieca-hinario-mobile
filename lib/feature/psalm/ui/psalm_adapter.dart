import 'package:mobile/_import.dart';

class PsalmAdapter extends ServiceTitledAdapter<PsalmsTitle, PsalmsContent> {
  PsalmAdapter({PsalmService? service}) : super(service ?? PsalmService());

  @override
  String get searchHint => 'Procurar salmo…';

  @override
  String textOf(PsalmsContent content) => StringUtil.replaceContent(content.content);

  @override
  String? personOf(PsalmsContent content) => content.person;

  @override
  bool emphasize(PsalmsContent content) => content.person != StringUtil.director;
}
