import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Botão redondo de ícone (44 px) com contorno discreto ou fundo rosa suave.
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool highlighted;
  final Color? iconColor;
  final double size;
  final double iconSize;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.highlighted = false,
    this.iconColor,
    this.size = 44,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null
        ? AppColors.disabled
        : iconColor ?? (highlighted ? AppColors.primary : AppColors.ink);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: highlighted ? AppColors.primarySoft : AppColors.background,
        shape: CircleBorder(side: highlighted ? BorderSide.none : const BorderSide(color: AppColors.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: iconSize, color: color),
          ),
        ),
      ),
    );
  }
}
