import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Rodapé da leitura: botões pequenos "Anterior" e "Próximo", um em cada canto.
class ContentNavButtons extends StatelessWidget {
  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const ContentNavButtons({super.key, this.hasPrevious = false, this.hasNext = false, this.onPrevious, this.onNext});

  static const _size = Size(0, 38);
  static const _text = TextStyle(fontSize: 13, fontWeight: FontWeight.w600);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      // Em ecrãs estreitos (ou letra grande) os botões encolhem em vez de transbordar.
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: hasPrevious ? onPrevious : null,
                icon: const Icon(AppIcon.chevronLeft, size: 18),
                label: const Text('Anterior'),
                style: OutlinedButton.styleFrom(
                  minimumSize: _size,
                  textStyle: _text,
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.only(left: 8, right: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: hasNext ? onNext : null,
                style: FilledButton.styleFrom(
                  minimumSize: _size,
                  textStyle: _text,
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.only(left: 16, right: 10),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [Text('Próximo'), SizedBox(width: 4), Icon(AppIcon.chevronRight, size: 18)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
