import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

/// Totais por tipo, numa grelha 2x2, que também servem de atalho para cada aba.
class HomeCategories extends StatefulWidget {
  const HomeCategories({super.key});

  @override
  State<HomeCategories> createState() => _HomeCategoriesState();
}

class _HomeCategoriesState extends State<HomeCategories> {
  Future<List<int>>? _counts;
  int? _sectionId;

  @override
  Widget build(BuildContext context) {
    final section = context.watch<SectionProvider>().section;
    if (_sectionId != section.id) {
      _sectionId = section.id;
      _counts = Future.wait([
        HymnNumberService().countBySection(section),
        LitanyService().countBySection(section),
        PsalmService().countBySection(section),
        InvocationService().countBySection(section),
      ]);
    }
    final nav = context.read<NavTabProvider>();

    return FutureBuilder<List<int>>(
      future: _counts,
      builder: (context, snapshot) {
        final c = snapshot.data;
        String? n(int i) => c == null ? null : '${c[i]}';
        Widget row(Widget a, Widget b) => Row(children: [a, const SizedBox(width: 10), b]);
        return Column(
          children: [
            row(
              _Tile(icon: AppIcon.musicNote, count: n(0), label: 'Hinos', onTap: nav.navToHymn),
              _Tile(icon: AppIcon.description, count: n(1), label: 'Litanias', onTap: nav.navToLitany),
            ),
            const SizedBox(height: 10),
            row(
              _Tile(icon: AppIcon.book, count: n(2), label: 'Salmos', onTap: nav.navToPsalm),
              _Tile(icon: AppIcon.mic, count: n(3), label: 'Invocações', onTap: nav.navToInvocation),
            ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;

  /// `null` enquanto carrega (mostra um bloco do esqueleto).
  final String? count;
  final String label;
  final VoidCallback onTap;

  const _Tile({required this.icon, required this.count, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
                  child: Icon(icon, size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (count == null)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: SkeletonShimmer(child: SkeletonBone(width: 44, height: 18)),
                        )
                      else
                        Text(
                          count!,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink),
                        ),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                      ),
                    ],
                  ),
                ),
                const Icon(AppIcon.chevronRight, size: 18, color: AppColors.inkFaint),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
