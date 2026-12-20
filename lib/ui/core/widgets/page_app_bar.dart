import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Barra do topo: logo, título, idioma e menu.
class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;

  const PageAppBar({super.key, required this.title, this.subtitle});

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 68,
      titleSpacing: 20,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Image.asset(AppAsset.logo, width: 30, height: 38, fit: BoxFit.contain),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    style: const TextStyle(fontSize: 12, color: AppColors.inkMuted, fontWeight: FontWeight.w500),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      actions: [
        const SectionSelector(),
        const SizedBox(width: 8),
        Builder(
          builder: (context) => ValueListenableBuilder<int>(
            // Ponto rosa quando há respostas por ler aos reportes de erro.
            valueListenable: ErrorReportService.unread,
            builder: (context, unread, child) => Badge(
              isLabelVisible: unread > 0,
              smallSize: 8,
              backgroundColor: AppColors.primary,
              offset: const Offset(-2, 2),
              child: child,
            ),
            child: RoundIconButton(
              icon: AppIcon.menu,
              tooltip: 'Menu',
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}
