import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Regista o acesso e abre a leitura do item.
Future<void> openTitledReader<T, C>(BuildContext context, TitledAdapter<T, C> adapter, T item) {
  adapter.recordAccess(item);
  return openReader(context, TitledReaderSheet<T, C>(adapter: adapter, item: item));
}

class TitledReaderSheet<T, C> extends StatefulWidget {
  final TitledAdapter<T, C> adapter;
  final T item;

  const TitledReaderSheet({super.key, required this.adapter, required this.item});

  @override
  State<TitledReaderSheet<T, C>> createState() => _TitledReaderSheetState<T, C>();
}

class _TitledReaderSheetState<T, C> extends State<TitledReaderSheet<T, C>> with FontSizeAdjustment {
  late T _current = widget.item;
  late bool _isFavorite = widget.adapter.isFavorite(widget.item);
  late Future<Result<List<C>>> _contents = widget.adapter.findContents(_current);
  T? _next;
  T? _previous;

  TitledAdapter<T, C> get _adapter => widget.adapter;

  @override
  void initState() {
    super.initState();
    _loadNeighbours();
  }

  Future<void> _loadNeighbours() async {
    final results = await Future.wait([_adapter.findNext(_current), _adapter.findPrevious(_current)]);
    if (!mounted) return;
    setState(() {
      _next = results[0].when(ok: (v) => v, error: (_) => null);
      _previous = results[1].when(ok: (v) => v, error: (_) => null);
    });
  }

  void _show(T? item) {
    if (item == null) return;
    _adapter.recordAccess(item);
    setState(() {
      _current = item;
      _isFavorite = _adapter.isFavorite(item);
      _contents = _adapter.findContents(item);
      _next = null;
      _previous = null;
    });
    _loadNeighbours();
  }

  Future<void> _toggleFavorite() async {
    final value = await _adapter.toggleFavorite(_current);
    if (mounted) setState(() => _isFavorite = value);
  }

  Future<String?> _fullText() async {
    final result = await _contents;
    return result.when(ok: (list) => _adapter.plainText(_current, list), error: (_) => null);
  }

  @override
  Widget build(BuildContext context) {
    final next = _next;
    return ReaderSheet(
      title: _adapter.nameOf(_current),
      subtitle: '${_adapter.positionOf(_current)} · ${_adapter.sectionNameOf(_current)}',
      isFavorite: _isFavorite,
      onFavorite: _toggleFavorite,
      onShare: () async {
        final text = await _fullText();
        if (text != null) ContentItemActions.share(text, subject: _adapter.nameOf(_current));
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
      nextLabel: next == null ? 'Próximo' : 'Próximo: ${_adapter.nameOf(next)}',
      body: FutureBuilder<Result<List<C>>>(
        key: ValueKey(_adapter.idOf(_current)),
        future: _contents,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          return snapshot.data?.when(
                ok: (items) => items.isEmpty
                    ? const EmptyState(title: 'Sem texto', message: 'Este item ainda não tem conteúdo.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 20),
                        itemBuilder: (context, i) {
                          final c = items[i];
                          final person = _adapter.personOf(c);
                          final congregation = _adapter.emphasize(c);
                          return ReaderBlock(
                            label: person == null ? null : StringUtil.getPersonLabel(person),
                            labelColor: congregation ? AppColors.primary : AppColors.inkMuted,
                            reference: _adapter.referenceOf(c),
                            text: _adapter.textOf(c),
                            fontSize: currentFontSize,
                            emphasized: congregation,
                            highlighted: congregation,
                          );
                        },
                      ),
                error: (_) => const EmptyState(
                  title: 'Não foi possível carregar',
                  message: 'Verifique a ligação e tente de novo.',
                  icon: AppIcon.error,
                ),
              ) ??
              const SizedBox.shrink();
        },
      ),
    );
  }
}
