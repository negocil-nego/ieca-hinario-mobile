import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

/// Resultados da pesquisa de hinos (número, título ou letra).
class HymnSearch extends StatelessWidget {
  final String query;

  const HymnSearch({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    final section = context.watch<SectionProvider>().section;
    return SectionFutureBuilder<HymnsContent>(
      keyValue: '${query}_${section.id}',
      future: HymnContentService().search(query, section),
      empty: ListView(children: const [EmptyState(title: 'Nenhum hino encontrado')]),
      builder: (context, data) => SectionListView<HymnsContent>(
        items: data,
        itemBuilder: (context, item, _) => PageListTile(
          number: item.hymnsNumber.num,
          title: 'Hino ${item.hymnsNumber.num}',
          subtitle: StringUtil.replaceContent(item.content).replaceAll('\n', ' '),
          highlightQuery: query,
          onPressed: () => openHymnReader(context, item.hymnsNumber),
        ),
      ),
    );
  }
}
