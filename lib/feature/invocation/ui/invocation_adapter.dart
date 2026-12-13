import 'package:mobile/_import.dart';

class InvocationAdapter extends ServiceTitledAdapter<InvocationTitle, InvocationContent> {
  InvocationAdapter({InvocationService? service}) : super(service ?? InvocationService());

  @override
  String get searchHint => 'Procurar invocação…';

  @override
  String textOf(InvocationContent content) => StringUtil.replaceContent(content.content);

  @override
  String? referenceOf(InvocationContent content) => content.books;
}
