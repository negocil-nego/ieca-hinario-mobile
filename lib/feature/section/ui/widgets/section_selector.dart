import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

class SectionSelector extends StatefulWidget {
  final SectionViewModel? viewModel;

  const SectionSelector({
    super.key,
    this.viewModel
  });

  @override
  State<SectionSelector> createState() => _SectionSelectorState();
}

class _SectionSelectorState extends State<SectionSelector> {
  late final SectionViewModel _viewModel;
  late final Future<List<Section>> _sectionsFuture;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel ?? SectionViewModel();
    _sectionsFuture = _viewModel.load();
  }

  void _showSectionPicker(
    BuildContext context,
    List<Section> sections,
    Section currentSection,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Seção", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    "Selecione a secção do hinário",
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.only(left: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(AppIcon.close, size: 20),
                onPressed: () => Navigator.pop(ctx),
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        children: sections.map((section) {
          final isSelected = section.id == currentSection.id;
          return SimpleDialogOption(
            onPressed: () {
              Navigator.pop(ctx);
              this.context.read<SectionProvider>().updateDefault(section);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  section.name,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentSection = context.watch<SectionProvider>().section;

    return FutureBuilder<List<Section>>(
      future: _sectionsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(width: 40, child: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasError) {
          return const SizedBox(width: 40, child: Icon(AppIcon.error, color: Colors.grey));
        }

        final sections = snapshot.data ?? [];

        if (sections.isEmpty) {
          return const SizedBox.shrink();
        }

        return TextButton.icon(
          onPressed: () => _showSectionPicker(context, sections, currentSection),
          icon: const Icon(AppIcon.swap, size: 18),
          label: Text(currentSection.name, style: const TextStyle(fontSize: 12)),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        );
      },
    );
  }
}