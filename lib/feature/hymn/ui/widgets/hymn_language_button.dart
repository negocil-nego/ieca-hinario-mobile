import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Botão do cabeçalho do leitor que mostra a língua do hino (ex.: "PT") e,
/// ao tocar, deixa abrir o mesmo número noutra língua.
class HymnLanguageButton extends StatelessWidget {
  final Section section;
  final VoidCallback onPressed;

  const HymnLanguageButton({super.key, required this.section, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Mudar idioma (${section.name})',
      child: Material(
        color: AppColors.background,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
          child: SizedBox(
            height: 40,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(AppIcon.language, size: 18, color: AppColors.inkMuted),
                  const SizedBox(width: 6),
                  Text(
                    section.code.toUpperCase(),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Uma língua do hinário e o hino com o mesmo número nela (null se não existe).
typedef HymnTranslation = ({Section section, HymnsNumber? hymn});

/// Lista de línguas para o hino [number]. Devolve a escolha, ou null se fechar.
Future<HymnTranslation?> pickHymnLanguage(
  BuildContext context, {
  required int number,
  required Section current,
  required Future<List<HymnTranslation>> options,
}) {
  return showModalBottomSheet<HymnTranslation>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 20, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ler noutra língua',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                  const SizedBox(height: 2),
                  Text('Hino $number', style: const TextStyle(fontSize: 13, color: AppColors.inkMuted)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: FutureBuilder<List<HymnTranslation>>(
                future: options,
                builder: (context, snapshot) {
                  final items = snapshot.data;
                  if (items == null) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                    );
                  }
                  return ListView(
                    shrinkWrap: true,
                    children: [
                      for (final item in items)
                        _LanguageTile(
                          item: item,
                          number: number,
                          selected: item.section.id == current.id,
                          onTap: () => Navigator.pop(ctx, item),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LanguageTile extends StatelessWidget {
  final HymnTranslation item;
  final int number;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageTile({required this.item, required this.number, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final available = item.hymn != null;
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      selected: selected,
      selectedTileColor: AppColors.primarySoft,
      selectedColor: AppColors.primary,
      title: Text(
        item.section.name,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.primary : (available ? AppColors.ink : AppColors.inkMuted),
        ),
      ),
      subtitle: available
          ? null
          : Text('Hino $number não disponível', style: const TextStyle(fontSize: 12, color: AppColors.inkMuted)),
      trailing: selected ? const Icon(Icons.check, color: AppColors.primary) : null,
      onTap: onTap,
    );
  }
}

/// Aviso de que o hino não existe na língua escolhida.
Future<void> showHymnNotAvailable(BuildContext context, {required int number, required Section section}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.background,
      icon: const Icon(AppIcon.language, color: AppColors.primary),
      title: const Text('Hino não disponível'),
      content: Text('O Hino $number ainda não existe em ${section.name}.', textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
