import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

/// Botão do idioma (secção) do hinário.
class SectionSelector extends StatefulWidget {
  final SectionService? service;

  const SectionSelector({super.key, this.service});

  @override
  State<SectionSelector> createState() => _SectionSelectorState();
}

class _SectionSelectorState extends State<SectionSelector> {
  late final Future<Result<List<Section>>> _sections = (widget.service ?? SectionService()).findAll();

  Future<void> _pick(List<Section> sections, Section current) async {
    final picked = await showModalBottomSheet<Section>(
      context: context,
      useSafeArea: true,
      // Ajusta a altura à lista toda (o padrão corta a 9/16 do ecrã e escondia
      // o último idioma), até 85% do ecrã; acima disso a lista faz scroll.
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 20, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Idioma do hinário',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final s in sections)
                      ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        selected: s.id == current.id,
                        selectedTileColor: AppColors.primarySoft,
                        selectedColor: AppColors.primary,
                        title: Text(
                          s.name,
                          style: TextStyle(fontWeight: s.id == current.id ? FontWeight.w700 : FontWeight.w500),
                        ),
                        trailing: s.id == current.id ? const Icon(Icons.check, color: AppColors.primary) : null,
                        onTap: () => Navigator.pop(ctx, s),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) await context.read<SectionProvider>().select(picked);
  }

  @override
  Widget build(BuildContext context) {
    final current = context.watch<SectionProvider>().section;
    return FutureBuilder<Result<List<Section>>>(
      future: _sections,
      builder: (context, snapshot) {
        final sections = snapshot.data?.when(ok: (v) => v, error: (_) => <Section>[]) ?? const <Section>[];
        if (sections.isEmpty) return const SizedBox.shrink();
        return Tooltip(
          message: 'Idioma: ${current.name}',
          child: OutlinedButton.icon(
            onPressed: () => _pick(sections, current),
            icon: const Icon(AppIcon.language, size: 16, color: AppColors.inkMuted),
            label: Text(current.code.toUpperCase(), style: const TextStyle(fontSize: 13)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        );
      },
    );
  }
}
