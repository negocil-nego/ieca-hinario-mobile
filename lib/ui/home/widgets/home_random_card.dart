import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

/// Uma primeira estrofe escolhida ao acaso.
class RandomPick {
  final ContentKind kind;
  final String badge;
  final String title;
  final String detail;
  final String text;
  final Future<void> Function(BuildContext) open;

  const RandomPick({
    required this.kind,
    required this.badge,
    required this.title,
    required this.detail,
    required this.text,
    required this.open,
  });
}

/// Sorteia hinos, invocações, litanias e salmos.
class RandomPicker {
  RandomPicker({Random? random}) : _random = random ?? Random();

  final Random _random;
  final _groups = HymnGroupService();
  final _numbers = HymnNumberService();
  final _contents = HymnContentService();
  final _invocation = InvocationAdapter();
  final _litany = LitanyAdapter();
  final _psalm = PsalmAdapter();

  static const kinds = [ContentKind.hymn, ContentKind.invocation, ContentKind.litany, ContentKind.psalm];

  T _any<T>(List<T> list) => list[_random.nextInt(list.length)];

  Future<RandomPick?> pick(Section section, {ContentKind? avoid}) async {
    final order = [...kinds]..shuffle(_random);
    if (avoid != null && order.first == avoid && order.length > 1) order.add(order.removeAt(0));
    for (final kind in order) {
      final result = switch (kind) {
        ContentKind.hymn => await _hymn(section),
        ContentKind.invocation => await _titled(section, _invocation, 'Invocação'),
        ContentKind.litany => await _titled(section, _litany, 'Litania'),
        ContentKind.psalm => await _titled(section, _psalm, 'Salmo'),
      };
      if (result != null) return result;
    }
    return null;
  }

  Future<RandomPick?> _hymn(Section section) async {
    final groups = (await _groups.findBySection(section)).when(ok: (v) => v, error: (_) => <HymnsGroup>[]);
    if (groups.isEmpty) return null;
    final numbers = (await _numbers.findByHymnsGroup(_any(groups))).when(ok: (v) => v, error: (_) => <HymnsNumber>[]);
    if (numbers.isEmpty) return null;
    final hymn = _any(numbers);
    final stanzas = (await _contents.findByHymnNumber(hymn)).when(ok: (v) => v, error: (_) => <HymnsContent>[]);
    if (stanzas.isEmpty) return null;
    final first = stanzas.firstWhere((s) => !s.isChoir, orElse: () => stanzas.first);
    return RandomPick(
      kind: ContentKind.hymn,
      badge: 'Hino',
      title: 'Hino ${hymn.num}',
      detail: hymn.hymnsGroup.name,
      text: StringUtil.replaceContent(first.content),
      open: (context) => openHymnReader(context, hymn),
    );
  }

  Future<RandomPick?> _titled<T, C>(Section section, TitledAdapter<T, C> adapter, String badge) async {
    final items = (await adapter.findBySection(section)).when(ok: (v) => v, error: (_) => <T>[]);
    if (items.isEmpty) return null;
    final item = _any(items);
    final first = (await adapter.findFirstContent(item)).when(ok: (v) => v, error: (_) => null);
    if (first == null) return null;
    final reference = adapter.referenceOf(first);
    return RandomPick(
      kind: adapter.kind,
      badge: badge,
      title: adapter.nameOf(item),
      detail: reference != null && reference.isNotEmpty ? reference : 'Primeiro versículo',
      text: adapter.textOf(first),
      open: (context) => openTitledReader(context, adapter, item),
    );
  }
}

class HomeRandomCard extends StatefulWidget {
  const HomeRandomCard({super.key});

  @override
  State<HomeRandomCard> createState() => _HomeRandomCardState();
}

class _HomeRandomCardState extends State<HomeRandomCard> {
  final _picker = RandomPicker();
  Future<RandomPick?>? _future;
  RandomPick? _last;
  int? _sectionId;

  void _shuffle(Section section) {
    setState(() {
      _future = _picker.pick(section, avoid: _last?.kind).then((p) => _last = p);
    });
  }

  @override
  Widget build(BuildContext context) {
    final section = context.watch<SectionProvider>().section;
    if (_sectionId != section.id) {
      _sectionId = section.id;
      _future = _picker.pick(section).then((p) => _last = p);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryBorder),
        boxShadow: const [BoxShadow(color: AppColors.primaryShadow, blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: FutureBuilder<RandomPick?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const RandomCardSkeleton();
          }
          final pick = snapshot.data;
          if (pick == null) {
            return const EmptyState(
              title: 'Sem conteúdo',
              message: 'Este idioma ainda não tem hinos, invocações ou salmos.',
            );
          }
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Column(
              key: ValueKey('${pick.kind}_${pick.title}'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        pick.badge,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        pick.detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  pick.title,
                  style: const TextStyle(fontSize: 17, height: 1.2, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  pick.text,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, height: 1.5, color: AppColors.inkSoft),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => pick.open(context),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(AppIcon.arrowForward, size: 18),
                          label: const Text('Ler completo', maxLines: 1, overflow: TextOverflow.ellipsis),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _shuffle(section),
                      icon: const Icon(AppIcon.shuffle, size: 18),
                      label: const Text('Outro'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.inkMuted,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      onPressed: () => ContentItemActions.share('${pick.title}\n\n${pick.text}', subject: pick.title),
                      tooltip: 'Partilhar',
                      icon: const Icon(AppIcon.share, size: 18, color: AppColors.inkMuted),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
