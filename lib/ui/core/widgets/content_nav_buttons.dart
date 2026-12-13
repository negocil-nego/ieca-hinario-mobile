import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Rodapé da leitura: "Anterior" e "Próximo".
class ContentNavButtons extends StatelessWidget {
  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final String nextLabel;

  const ContentNavButtons({
    super.key,
    this.hasPrevious = false,
    this.hasNext = false,
    this.onPrevious,
    this.onNext,
    this.nextLabel = 'Próximo',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.divider))),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: hasPrevious ? onPrevious : null,
            icon: const Icon(AppIcon.chevronLeft, size: 20),
            label: const Text('Anterior'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52), padding: const EdgeInsets.only(left: 12, right: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: hasNext ? onNext : null,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: Text(nextLabel, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 6),
                  const Icon(AppIcon.chevronRight, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
