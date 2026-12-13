import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

enum ActivityFilter { recent, mostRead, favourites }

/// Um item lido ou guardado, de qualquer tipo.
class ActivityItem {
  final String badge;
  final String title;
  final String kindLabel;
  final DateTime? lastAccessedAt;
  final int accessCount;
  final Future<void> Function(BuildContext) open;

  const ActivityItem({
    required this.badge,
    required this.title,
    required this.kindLabel,
    required this.lastAccessedAt,
    required this.accessCount,
    required this.open,
  });
}

/// Junta hinos, litanias, salmos e invocações numa só lista.
class ActivityLoader {
  final _hymns = HymnNumberService();
  final _adapters = <(TitledAdapter<dynamic, dynamic>, String)>[
    (LitanyAdapter(), 'Litania'),
    (PsalmAdapter(), 'Salmo'),
    (InvocationAdapter(), 'Invocação'),
  ];

  static const limit = 5;

  Future<List<ActivityItem>> load(Section section, ActivityFilter filter) async {
    final hymnResult = switch (filter) {
      ActivityFilter.recent => _hymns.findLastAccessedBySection(section, limit: limit),
      ActivityFilter.mostRead => _hymns.findMostAccessedBySection(section, limit: limit),
      ActivityFilter.favourites => _hymns.findFavouritesBySection(section),
    };
    final items = <ActivityItem>[
      for (final h in (await hymnResult).when(ok: (v) => v, error: (_) => <HymnsNumber>[]))
        ActivityItem(
          badge: '${h.num}',
          title: 'Hino ${h.num}',
          kindLabel: h.hymnsGroup.name,
          lastAccessedAt: h.lastAccessedAt,
          accessCount: h.accessCount,
          open: (context) => openHymnReader(context, h),
        ),
    ];
    for (final (adapter, label) in _adapters) {
      items.addAll(await _fromAdapter(adapter, label, section, filter));
    }

    switch (filter) {
      case ActivityFilter.recent:
        items.sort((a, b) => (b.lastAccessedAt ?? DateTime(0)).compareTo(a.lastAccessedAt ?? DateTime(0)));
      case ActivityFilter.mostRead:
        items.sort((a, b) => b.accessCount.compareTo(a.accessCount));
      case ActivityFilter.favourites:
        break;
    }
    return items.take(filter == ActivityFilter.favourites ? 8 : limit).toList();
  }

  Future<List<ActivityItem>> _fromAdapter<T, C>(
    TitledAdapter<T, C> adapter,
    String label,
    Section section,
    ActivityFilter filter,
  ) async {
    final result = await switch (filter) {
      ActivityFilter.recent => adapter.findRecent(section, limit: limit),
      ActivityFilter.mostRead => adapter.findMostAccessed(section, limit: limit),
      ActivityFilter.favourites => adapter.findFavourites(section),
    };
    return result.when(
      ok: (list) => [
        for (final item in list)
          ActivityItem(
            badge: '${adapter.positionOf(item)}',
            title: adapter.nameOf(item),
            kindLabel: label,
            lastAccessedAt: _stateOf(item).$1,
            accessCount: _stateOf(item).$2,
            open: (context) => openTitledReader(context, adapter, item),
          ),
      ],
      error: (_) => const [],
    );
  }

  static (DateTime?, int) _stateOf(Object? item) => switch (item) {
    LitanyTitle t => (t.lastAccessedAt, t.accessCount),
    PsalmsTitle t => (t.lastAccessedAt, t.accessCount),
    InvocationTitle t => (t.lastAccessedAt, t.accessCount),
    _ => (null, 0),
  };
}

/// "Continuar a ler": recentes, mais lidos e favoritos.
class HomeActivity extends StatefulWidget {
  const HomeActivity({super.key});

  @override
  State<HomeActivity> createState() => _HomeActivityState();
}

class _HomeActivityState extends State<HomeActivity> {
  final _loader = ActivityLoader();
  ActivityFilter _filter = ActivityFilter.recent;
  Future<List<ActivityItem>>? _future;
  int? _sectionId;
  NavTab? _lastTab;

  void _reload(Section section) => _future = _loader.load(section, _filter);

  Future<void> _open(ActivityItem item, Section section) async {
    await item.open(context);
    if (mounted) setState(() => _reload(section));
  }

  @override
  Widget build(BuildContext context) {
    final section = context.watch<SectionProvider>().section;
    final tab = context.watch<NavTabProvider>().tab;
    // Recarrega ao mudar de idioma ou ao voltar ao Início.
    if (_sectionId != section.id || (tab == NavTab.home && _lastTab != NavTab.home)) {
      _sectionId = section.id;
      _reload(section);
    }
    _lastTab = tab;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Continuar a ler',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (f, label) in const [
              (ActivityFilter.recent, 'Recentes'),
              (ActivityFilter.mostRead, 'Mais lidos'),
              (ActivityFilter.favourites, 'Favoritos'),
            ])
              _FilterChip(
                label: label,
                selected: _filter == f,
                onTap: () => setState(() {
                  _filter = f;
                  _reload(section);
                }),
              ),
          ],
        ),
        const SizedBox(height: 6),
        FutureBuilder<List<ActivityItem>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
            }
            final items = snapshot.data ?? const [];
            if (items.isEmpty) {
              return EmptyState(
                title: _filter == ActivityFilter.favourites ? 'Sem favoritos ainda' : 'Ainda não leu nada',
                message: _filter == ActivityFilter.favourites
                    ? 'Toque no coração ao ler um hino para o guardar aqui.'
                    : 'Os hinos e leituras que abrir aparecem aqui.',
                icon: _filter == ActivityFilter.favourites ? AppIcon.favoriteBorder : AppIcon.history,
              );
            }
            return Column(
              children: [
                for (final item in items) _ActivityRow(item: item, filter: _filter, onTap: () => _open(item, section)),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.background,
      shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.primarySoft : AppColors.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? AppColors.primary : AppColors.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final ActivityItem item;
  final ActivityFilter filter;
  final VoidCallback onTap;

  const _ActivityRow({required this.item, required this.filter, required this.onTap});

  static String _when(DateTime? at) {
    if (at == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(at.year, at.month, at.day);
    final diff = today.difference(day).inDays;
    final time = '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    if (diff == 0) return 'hoje, $time';
    if (diff == 1) return 'ontem';
    return '${at.day.toString().padLeft(2, '0')}/${at.month.toString().padLeft(2, '0')}/${at.year}';
  }

  @override
  Widget build(BuildContext context) {
    final extra = switch (filter) {
      ActivityFilter.recent => _when(item.lastAccessedAt),
      ActivityFilter.mostRead => item.accessCount == 1 ? '1 leitura' : '${item.accessCount} leituras',
      ActivityFilter.favourites => '',
    };
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
              child: Text(
                item.badge,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    extra.isEmpty ? item.kindLabel : '${item.kindLabel} · $extra',
                    style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                  ),
                ],
              ),
            ),
            const Icon(AppIcon.chevronRight, size: 20, color: AppColors.disabled),
          ],
        ),
      ),
    );
  }
}
