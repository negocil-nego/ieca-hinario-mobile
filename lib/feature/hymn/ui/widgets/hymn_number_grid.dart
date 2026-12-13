import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Título do grupo e grelha de números de hinos.
class HymnNumberGrid extends StatefulWidget {
  final HymnsGroup hymnsGroup;
  final HymnGridMode mode;
  final VoidCallback? onChanged;

  const HymnNumberGrid({super.key, required this.hymnsGroup, this.mode = HymnGridMode.normal, this.onChanged});

  @override
  State<HymnNumberGrid> createState() => _HymnNumberGridState();
}

class _HymnNumberGridState extends State<HymnNumberGrid> {
  final _service = HymnNumberService();
  late Future<Result<List<HymnsNumber>>> _future = _fetch();

  Future<Result<List<HymnsNumber>>> _fetch() => switch (widget.mode) {
    HymnGridMode.additional => _service.findAdditionalByGroup(widget.hymnsGroup),
    HymnGridMode.favourites => _service.findFavouritesByGroup(widget.hymnsGroup),
    HymnGridMode.normal => _service.findByHymnsGroup(widget.hymnsGroup),
  };

  Future<void> _open(HymnsNumber hymn) async {
    await openHymnReader(context, hymn);
    if (!mounted) return;
    setState(() {
      _future = _fetch();
    });
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.hymnsGroup;
    return FutureBuilder<Result<List<HymnsNumber>>>(
      future: _future,
      builder: (context, snapshot) {
        final items = snapshot.data?.when(ok: (v) => v, error: (_) => <HymnsNumber>[]) ?? const <HymnsNumber>[];
        if (snapshot.connectionState != ConnectionState.waiting && items.isEmpty) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      group.name,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                  ),
                  if (group.beginning > 0)
                    Text(
                      '${group.beginning} – ${group.finished}',
                      style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (snapshot.connectionState == ConnectionState.waiting)
                const SizedBox(height: 60, child: Center(child: CircularProgressIndicator()))
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 60,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) => _HymnNumberTile(hymn: items[i], onTap: () => _open(items[i])),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HymnNumberTile extends StatelessWidget {
  final HymnsNumber hymn;
  final VoidCallback onTap;

  const _HymnNumberTile({required this.hymn, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Hino ${hymn.num}${hymn.isFavorite ? ', favorito' : ''}',
      child: Material(
        color: AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Stack(
            children: [
              Center(
                child: Text(
                  '${hymn.num}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
              ),
              if (hymn.isFavorite)
                const Positioned(top: 7, right: 7, child: Icon(AppIcon.favorite, size: 12, color: AppColors.primary)),
            ],
          ),
        ),
      ),
    );
  }
}
