import 'package:mobile/_import.dart';

class LitanyAdapter extends ServiceTitledAdapter<LitanyTitle, LitanyContent> {
  LitanyAdapter({LitanyService? service}) : super(service ?? LitanyService());

  @override
  String get searchHint => 'Procurar litania…';

  @override
  String textOf(LitanyContent content) => StringUtil.replaceContent(content.content);

  @override
  String? referenceOf(LitanyContent content) => content.books;

  @override
  String? personOf(LitanyContent content) => content.person;

  @override
  bool emphasize(LitanyContent content) => content.person != StringUtil.director;
}
