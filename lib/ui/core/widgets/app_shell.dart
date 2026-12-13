import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

class _Destination {
  final NavTab tab;
  final String label;
  final String title;
  final String? subtitle;
  final Widget Function(Color color) icon;
  final Widget screen;

  const _Destination(this.tab, this.label, this.title, this.subtitle, this.icon, this.screen);
}

/// Estrutura principal: barra superior, conteúdo da aba e navegação inferior.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static final _destinations = [
    _Destination(
      NavTab.home,
      'Início',
      'Hinário IECA',
      null,
      (c) => AppIcon.homeIcon(size: 22, color: c, strokeWidth: 1.6),
      const HomeScreen(),
    ),
    _Destination(
      NavTab.hymn,
      'Hinos',
      'Hinos',
      'Encontre o seu louvor',
      (c) => AppIcon.hymnIcon(size: 22, color: c, strokeWidth: 1.6),
      const HymnScreen(),
    ),
    _Destination(
      NavTab.litany,
      'Litanias',
      'Litanias',
      'Leitura responsiva',
      (c) => AppIcon.litanyIcon(size: 22, color: c, strokeWidth: 1.6),
      TitledScreen(adapter: LitanyAdapter()),
    ),
    _Destination(
      NavTab.psalm,
      'Salmos',
      'Salmos',
      'Leitura dos salmos',
      (c) => AppIcon.psalmIcon(size: 22, color: c, strokeWidth: 1.6),
      TitledScreen(adapter: PsalmAdapter()),
    ),
    _Destination(
      NavTab.invocation,
      'Invocação',
      'Invocações',
      'Para abrir o culto',
      (c) => AppIcon.invocationIcon(size: 22, color: c, strokeWidth: 1.6),
      TitledScreen(adapter: InvocationAdapter()),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavTabProvider>();
    final current = _destinations[nav.navIndex];

    return Scaffold(
      appBar: PageAppBar(title: current.title, subtitle: current.subtitle),
      drawer: const AppDrawer(),
      body: IndexedStack(index: nav.navIndex, children: [for (final d in _destinations) d.screen]),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: NavigationBar(
          selectedIndex: nav.navIndex,
          onDestinationSelected: (i) => nav.select(NavTab.values[i]),
          destinations: [
            for (final d in _destinations)
              NavigationDestination(
                icon: d.icon(AppColors.inkFaint),
                selectedIcon: d.icon(AppColors.primary),
                label: d.label,
              ),
          ],
        ),
      ),
    );
  }
}
