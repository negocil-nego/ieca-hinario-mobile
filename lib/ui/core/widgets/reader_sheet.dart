import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Abre um ecrã de leitura em ecrã inteiro.
Future<void> openReader(BuildContext context, Widget sheet) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: BoxConstraints(maxWidth: double.infinity, maxHeight: MediaQuery.sizeOf(context).height),
    builder: (_) => sheet,
  );
}

/// Estrutura comum da leitura: cabeçalho, ferramentas, texto e navegação.
class ReaderSheet extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onShare;
  final VoidCallback? onCopy;
  final VoidCallback onDecreaseFont;
  final VoidCallback onIncreaseFont;
  final Widget body;
  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final String nextLabel;

  const ReaderSheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.isFavorite,
    required this.onFavorite,
    required this.onShare,
    this.onCopy,
    required this.onDecreaseFont,
    required this.onIncreaseFont,
    required this.body,
    required this.hasPrevious,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
    this.nextLabel = 'Próximo',
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                RoundIconButton(icon: AppIcon.close, tooltip: 'Fechar', onPressed: () => Navigator.of(context).pop()),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                        ),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                RoundIconButton(
                  icon: isFavorite ? AppIcon.favorite : AppIcon.favoriteBorder,
                  tooltip: isFavorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                  highlighted: true,
                  onPressed: onFavorite,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Row(
              children: [
                _FontSizeControl(onDecrease: onDecreaseFont, onIncrease: onIncreaseFont),
                const Spacer(),
                if (onCopy != null) ...[
                  RoundIconButton(
                    icon: AppIcon.copy,
                    tooltip: 'Copiar tudo',
                    size: 40,
                    iconColor: AppColors.inkMuted,
                    onPressed: onCopy,
                  ),
                  const SizedBox(width: 8),
                ],
                RoundIconButton(
                  icon: AppIcon.share,
                  tooltip: 'Partilhar',
                  size: 40,
                  iconColor: AppColors.inkMuted,
                  onPressed: onShare,
                ),
                const SizedBox(width: 8),
                RoundIconButton(
                  icon: AppIcon.report,
                  tooltip: 'Reportar erro',
                  size: 40,
                  iconColor: AppColors.inkMuted,
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => const ReportErrorSheet(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: body),
          ContentNavButtons(
            hasPrevious: hasPrevious,
            hasNext: hasNext,
            onPrevious: onPrevious,
            onNext: onNext,
            nextLabel: nextLabel,
          ),
        ],
      ),
    );
  }
}

class _FontSizeControl extends StatelessWidget {
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _FontSizeControl({required this.onDecrease, required this.onIncrease});

  @override
  Widget build(BuildContext context) {
    Widget button(String label, double size, String tooltip, VoidCallback onTap) => Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 40,
          width: 48,
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
            ),
          ),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button('A−', 13, 'Diminuir texto', onDecrease),
          Container(width: 1, height: 18, color: AppColors.border),
          button('A+', 16, 'Aumentar texto', onIncrease),
        ],
      ),
    );
  }
}

/// Bloco de texto da leitura: etiqueta opcional, ações e texto.
class ReaderBlock extends StatelessWidget {
  final String? label;
  final Color labelColor;
  final String text;
  final double fontSize;
  final bool highlighted;
  final bool emphasized;
  final String? reference;

  const ReaderBlock({
    super.key,
    this.label,
    this.labelColor = AppColors.inkMuted,
    required this.text,
    required this.fontSize,
    this.highlighted = false,
    this.emphasized = false,
    this.reference,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (label != null && label!.isNotEmpty)
                    Text(
                      label!,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: labelColor),
                    ),
                  if (reference != null && reference!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        reference!,
                        style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: AppColors.inkMuted),
                      ),
                    ),
                ],
              ),
            ),
            ContentItemActions(text: text),
          ],
        ),
        const SizedBox(height: 4),
        SelectableText(
          text,
          style: TextStyle(
            fontSize: fontSize,
            height: 1.7,
            color: AppColors.ink,
            fontWeight: emphasized ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );

    if (!highlighted) return content;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 8, 16),
      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(20)),
      child: content,
    );
  }
}

/// Separadores do leitor (por exemplo "Letra" e "Partitura"): pílula rosa
/// suave no activo, sem cor cheia.
class ReaderTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  const ReaderTabs({super.key, required this.labels, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == selected,
                button: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onSelected(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == selected ? AppColors.primarySoft : null,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: i == selected ? FontWeight.w700 : FontWeight.w500,
                        color: i == selected ? AppColors.primary : AppColors.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
