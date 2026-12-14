import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

enum HymnGridMode { normal, additional, favourites }

/// Lista de grupos de hinos com a grelha de números.
class HymnGroupsTab extends StatefulWidget {
  final HymnGridMode mode;

  const HymnGroupsTab({super.key, required this.mode});

  @override
  State<HymnGroupsTab> createState() => _HymnGroupsTabState();
}

class _HymnGroupsTabState extends State<HymnGroupsTab> {
  final _groups = HymnGroupService();
  final _sections = SectionService();
  Future<Result<List<HymnsGroup>>>? _future;
  int? _sectionId;

  Future<Result<List<HymnsGroup>>> _fetch(Section section) async {
    switch (widget.mode) {
      case HymnGridMode.normal:
        return _groups.findBySection(section);
      case HymnGridMode.favourites:
        return _groups.findFavouriteBySection(section);
      case HymnGridMode.additional:
        // Os hinos adicionais só existem na secção em Português.
        final pt = await _sections.findByCode(SectionService.defaultCode);
        return pt.when(ok: _groups.findAdditionalBySection, error: (e) async => Result.error(e));
    }
  }

  void _reload() => setState(() => _future = null);

  @override
  Widget build(BuildContext context) {
    final section = context.watch<SectionProvider>().section;
    if (_future == null || _sectionId != section.id) {
      _sectionId = section.id;
      _future = _fetch(section);
    }
    final favourites = widget.mode == HymnGridMode.favourites;
    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: SectionFutureBuilder<HymnsGroup>(
        keyValue: _future,
        future: _future,
        loading: const HymnGroupsSkeleton(),
        empty: ListView(
          children: [
            favourites
                ? const EmptyState(
                    title: 'Sem favoritos',
                    message: 'Toque no coração de um hino para o guardar aqui.',
                    icon: AppIcon.favoriteBorder,
                  )
                : const EmptyState(),
          ],
        ),
        builder: (context, groups) => ListView.builder(
          padding: const EdgeInsets.only(bottom: 24),
          itemCount: groups.length,
          itemBuilder: (context, i) => HymnNumberGrid(
            key: ValueKey('${widget.mode}_${groups[i].id}'),
            hymnsGroup: groups[i],
            mode: widget.mode,
            onChanged: favourites ? _reload : null,
          ),
        ),
      ),
    );
  }
}
