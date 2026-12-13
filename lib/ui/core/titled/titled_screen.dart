import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

/// Ecrã de lista com pesquisa e abas Normal / Favoritos.
class TitledScreen<T, C> extends StatefulWidget {
  final TitledAdapter<T, C> adapter;

  const TitledScreen({super.key, required this.adapter});

  @override
  State<TitledScreen<T, C>> createState() => _TitledScreenState<T, C>();
}

class _TitledScreenState<T, C> extends State<TitledScreen<T, C>> {
  final _search = TextEditingController();
  final _query = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _search.dispose();
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adapter = widget.adapter;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: [
          SearchInput(
            controller: _search,
            hintText: adapter.searchHint,
            onReset: () {
              _search.clear();
              _query.value = null;
            },
            onChanged: (v) => _query.value = v.trim().isEmpty ? null : v.trim(),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ValueListenableBuilder<String?>(
              valueListenable: _query,
              builder: (context, query, _) {
                if (query != null) {
                  return _TitledList<T, C>(
                    key: ValueKey('search_$query'),
                    adapter: adapter,
                    fetch: (s) => adapter.search(query, s),
                    highlight: query,
                  );
                }
                return ContentTabScreen(
                  normalTab: _TitledList<T, C>(adapter: adapter, fetch: adapter.findBySection),
                  favouritesTab: _TitledList<T, C>(
                    adapter: adapter,
                    fetch: adapter.findFavourites,
                    empty: const EmptyState(
                      title: 'Sem favoritos',
                      message: 'Toque no coração de um item para o guardar aqui.',
                      icon: AppIcon.favoriteBorder,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TitledList<T, C> extends StatefulWidget {
  final TitledAdapter<T, C> adapter;
  final Future<Result<List<T>>> Function(Section) fetch;
  final String? highlight;
  final Widget? empty;

  const _TitledList({super.key, required this.adapter, required this.fetch, this.highlight, this.empty});

  @override
  State<_TitledList<T, C>> createState() => _TitledListState<T, C>();
}

class _TitledListState<T, C> extends State<_TitledList<T, C>> {
  Future<Result<List<T>>>? _future;
  int? _sectionId;
  int _version = 0;

  void _reload() => setState(() => _version++);

  @override
  Widget build(BuildContext context) {
    final section = context.watch<SectionProvider>().section;
    if (_future == null || _sectionId != section.id || _version > 0) {
      _future = widget.fetch(section);
      _sectionId = section.id;
      _version = 0;
    }
    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: SectionFutureBuilder<T>(
        keyValue: _future,
        future: _future,
        empty: ListView(children: [widget.empty ?? const EmptyState()]),
        builder: (context, items) => SectionListView<T>(
          items: items,
          itemBuilder: (context, item, _) => TitledListTile<T, C>(
            key: ValueKey(widget.adapter.idOf(item)),
            adapter: widget.adapter,
            item: item,
            highlightQuery: widget.highlight,
            onClosed: _reload,
          ),
        ),
      ),
    );
  }
}
