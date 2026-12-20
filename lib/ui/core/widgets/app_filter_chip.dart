import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Pílula de escolha: rosa suave quando está activa, contorno cinzento quando não.
///
/// Usada nos filtros de "Continuar a ler" e nas versões da partitura.
class AppFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const AppFilterChip({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.background,
      shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.primarySoft : AppColors.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? AppColors.primary : AppColors.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
