import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Regista o acesso e abre a leitura do hino.
Future<void> openHymnReader(BuildContext context, HymnsNumber hymn) {
  unawaited(HymnNumberService().updateLastAccessed(hymn.id));
  return openReader(context, HymnReaderSheet(hymnNumber: hymn));
}

class HymnReaderSheet extends StatefulWidget {
  final HymnsNumber hymnNumber;

  const HymnReaderSheet({super.key, required this.hymnNumber});

  @override
  State<HymnReaderSheet> createState() => _HymnReaderSheetState();
}

class _HymnReaderSheetState extends State<HymnReaderSheet> with FontSizeAdjustment {
  final _numbers = HymnNumberService();
  final _contents = HymnContentService();
  final _sections = SectionService();

  late HymnsNumber _current = widget.hymnNumber;
  late bool _isFavorite = widget.hymnNumber.isFavorite;
  late Future<Result<List<HymnsContent>>> _stanzas = _contents.findByHymnNumber(_current);
  HymnsNumber? _next;
  HymnsNumber? _previous;

  /// 0 = Letra, 1 = Partitura. A partitura só carrega quando é aberta.
  int _tab = 0;
  bool _scoreOpened = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadNeighbours());
  }

  Future<void> _loadFavorite() async {
    final id = _current.id;
    final value = await _numbers.isFavorite(id);
    if (mounted && id == _current.id) setState(() => _isFavorite = value);
  }

  Future<void> _loadNeighbours() async {
    unawaited(_loadFavorite());
    final results = await Future.wait([_numbers.findNext(_current), _numbers.findPrevious(_current)]);
    if (!mounted) return;
    setState(() {
      _next = results[0].when(ok: (v) => v, error: (_) => null);
      _previous = results[1].when(ok: (v) => v, error: (_) => null);
    });
  }

  void _show(HymnsNumber? hymn) {
    if (hymn == null) return;
    unawaited(_numbers.updateLastAccessed(hymn.id));
    setState(() {
      _current = hymn;
      _isFavorite = hymn.isFavorite;
      _stanzas = _contents.findByHymnNumber(hymn);
      _next = null;
      _previous = null;
    });
    unawaited(_loadNeighbours());
  }

  /// O mesmo número em cada língua do hinário (null onde não existe).
  Future<List<HymnTranslation>> _translations() async {
    final sections = (await _sections.findAll()).when(ok: (v) => v, error: (_) => <Section>[]);
    final num = _current.num;
    return Future.wait([
      for (final section in sections)
        _numbers
            .findByNumberAndSection(num, section)
            .then((r) => (section: section, hymn: r.when(ok: (v) => v, error: (_) => null))),
    ]);
  }

  Future<void> _changeLanguage() async {
    final current = _current;
    final picked = await pickHymnLanguage(
      context,
      number: current.num,
      current: current.hymnsGroup.section,
      options: _translations(),
    );
    if (picked == null || !mounted || current.id != _current.id) return;
    final hymn = picked.hymn;
    if (hymn == null) {
      await showHymnNotAvailable(context, number: current.num, section: picked.section);
      return;
    }
    if (hymn.id != current.id) _show(hymn);
  }

  Future<void> _toggleFavorite() async {
    final value = await _numbers.toggleFavorite(_current.id);
    if (mounted) setState(() => _isFavorite = value);
  }

  static List<String> _labels(List<HymnsContent> items) {
    var verse = 0;
    return [for (final item in items) item.isChoir ? 'Refrão' : 'Verso ${++verse}'];
  }

  Future<String?> _fullText() async {
    final result = await _stanzas;
    return result.when(
      ok: (items) {
        final labels = _labels(items);
        final buffer = StringBuffer('${_current.num} - ${_current.label}\n\n');
        for (var i = 0; i < items.length; i++) {
          buffer
            ..writeln(labels[i].toUpperCase())
            ..writeln(StringUtil.replaceContent(items[i].content))
            ..writeln();
        }
        return buffer.toString().trim();
      },
      error: (_) => null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final next = _next;
    return ReaderSheet(
      title: 'Hino ${_current.num}',
      subtitle: [_current.hymnsGroup.name, _current.label].where((s) => s.trim().isNotEmpty).join(' · '),
      headerAction: HymnLanguageButton(section: _current.hymnsGroup.section, onPressed: _changeLanguage),
      report: ReportTarget(
        kind: ContentKind.hymn,
        itemId: _current.id,
        title: 'Hino ${_current.num}${_current.label.trim().isEmpty ? '' : ' - ${_current.label.trim()}'}',
        section: _current.hymnsGroup.section.name,
      ),
      isFavorite: _isFavorite,
      onFavorite: _toggleFavorite,
      onShare: () async {
        final text = await _fullText();
        if (text != null) ContentItemActions.share(text, subject: '${_current.num} - ${_current.label}');
      },
      onCopy: () async {
        final text = await _fullText();
        if (text != null && context.mounted) ContentItemActions.copy(context, text);
      },
      onDecreaseFont: () => adjustFontSize(-2),
      onIncreaseFont: () => adjustFontSize(2),
      hasPrevious: _previous != null,
      hasNext: next != null,
      onPrevious: () => _show(_previous),
      onNext: () => _show(_next),
      body: Column(
        children: [
          // Em ecrã inteiro fica só o conteúdo do separador escolhido.
          Builder(
            builder: (context) => ReaderFullscreen.of(context)
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
                    child: ReaderTabs(
                      labels: const ['Letra', 'Partitura'],
                      selected: _tab,
                      onSelected: (i) => setState(() {
                        _tab = i;
                        if (i == 1) _scoreOpened = true;
                      }),
                    ),
                  ),
          ),
          Expanded(
            child: IndexedStack(
              index: _tab,
              children: [
                _lyrics(),
                if (_scoreOpened)
                  HymnScoreView(key: ValueKey(_current.id), hymn: _current)
                else
                  const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _lyrics() {
    return FutureBuilder<Result<List<HymnsContent>>>(
      key: ValueKey(_current.id),
      future: _stanzas,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ReaderTextSkeleton();
        }
        return snapshot.data?.when(
              ok: (items) {
                if (items.isEmpty) {
                  return const EmptyState(title: 'Sem letra', message: 'Este hino ainda não tem estrofes.');
                }
                final labels = _labels(items);
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 20),
                  itemBuilder: (context, i) => ReaderBlock(
                    label: labels[i],
                    labelColor: items[i].isChoir ? AppColors.primary : AppColors.inkMuted,
                    text: StringUtil.replaceContent(items[i].content),
                    fontSize: currentFontSize,
                    highlighted: items[i].isChoir,
                    emphasized: items[i].isChoir,
                  ),
                );
              },
              error: (_) => const EmptyState(
                title: 'Não foi possível carregar',
                message: 'Verifique a ligação e tente de novo.',
                icon: AppIcon.error,
              ),
            ) ??
            const SizedBox.shrink();
      },
    );
  }
}
