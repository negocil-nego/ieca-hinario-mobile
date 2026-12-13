import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

/// Totais por tipo, que também servem de atalho para cada aba.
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
        String n(int i) => c == null ? '–' : '${c[i]}';
        return Row(
          children: [
            _Tile(icon: AppIcon.musicNote, count: n(0), label: 'Hinos', onTap: nav.navToHymn),
            const SizedBox(width: 10),
            _Tile(icon: AppIcon.description, count: n(1), label: 'Litanias', onTap: nav.navToLitany),
            const SizedBox(width: 10),
            _Tile(icon: AppIcon.book, count: n(2), label: 'Salmos', onTap: nav.navToPsalm),
            const SizedBox(width: 10),
            _Tile(icon: AppIcon.mic, count: n(3), label: 'Invocações', onTap: nav.navToInvocation),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String count;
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
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 12),
            child: Column(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
                  child: Icon(icon, size: 18, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                Text(count, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.ink)),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.inkMuted)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
