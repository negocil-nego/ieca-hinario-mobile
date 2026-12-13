import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Linha com o nome e o início do primeiro texto.
class TitledListTile<T, C> extends StatefulWidget {
  final TitledAdapter<T, C> adapter;
  final T item;
  final String? highlightQuery;
  final VoidCallback? onClosed;

  const TitledListTile({super.key, required this.adapter, required this.item, this.highlightQuery, this.onClosed});

  @override
  State<TitledListTile<T, C>> createState() => _TitledListTileState<T, C>();
}

class _TitledListTileState<T, C> extends State<TitledListTile<T, C>> {
  late bool _isFavorite = widget.adapter.isFavorite(widget.item);
  late final Future<Result<C>> _first = widget.adapter.findFirstContent(widget.item);

  Future<void> _open() async {
    await openTitledReader(context, widget.adapter, widget.item);
    widget.onClosed?.call();
  }

  Future<void> _toggle() async {
    final value = await widget.adapter.toggleFavorite(widget.item);
    if (mounted) setState(() => _isFavorite = value);
  }

  @override
  Widget build(BuildContext context) {
    final adapter = widget.adapter;
    return FutureBuilder<Result<C>>(
      future: _first,
      builder: (context, snapshot) {
        final preview = snapshot.data?.when(ok: (c) => adapter.textOf(c), error: (_) => '') ?? '';
        return PageListTile(
          number: adapter.positionOf(widget.item),
          title: adapter.nameOf(widget.item),
          subtitle: preview.replaceAll('\n', ' '),
          highlightQuery: widget.highlightQuery,
          isFavorite: _isFavorite,
          onPressed: _open,
          onFavorite: _toggle,
        );
      },
    );
  }
}
