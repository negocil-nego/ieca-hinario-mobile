import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Abas Normal / Adicionais / Favoritos num controlo segmentado.
class ContentTabScreen extends StatelessWidget {
  final Widget normalTab;
  final Widget favouritesTab;
  final Widget? additionalTab;

  const ContentTabScreen({
    super.key,
    required this.normalTab,
    required this.favouritesTab,
    this.additionalTab,
  });

  @override
  Widget build(BuildContext context) {
    final hasAdditional = additionalTab != null;
    return DefaultTabController(
      length: hasAdditional ? 3 : 2,
      child: Column(
        children: [
          SegmentedTabBar(tabs: ['Normal', if (hasAdditional) 'Adicionais', 'Favoritos']),
          const SizedBox(height: 12),
          Expanded(
            child: TabBarView(
              children: [normalTab, ?additionalTab, favouritesTab],
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra de abas com fundo cinza e a aba ativa em branco.
class SegmentedTabBar extends StatelessWidget implements PreferredSizeWidget {
  final List<String> tabs;
  final TabController? controller;

  const SegmentedTabBar({super.key, required this.tabs, this.controller});

  @override
  Size get preferredSize => const Size.fromHeight(44);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(14)),
      child: TabBar(
        controller: controller,
        tabs: [for (final t in tabs) Tab(text: t, height: 36)],
      ),
    );
  }
}
