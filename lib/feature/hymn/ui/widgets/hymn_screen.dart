import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

class HymnScreen extends StatefulWidget {
  const HymnScreen({super.key});
  @override
  State<HymnScreen> createState() => _HymnScreenState();
}

class _HymnScreenState extends State<HymnScreen> {
  final TextEditingController _search = TextEditingController();
  final ValueNotifier<String?> _query = ValueNotifier(null);
  final HymnScreenViewmodel _viewModel = HymnScreenViewmodel();

  void _onSearchReset() {
    _search.clear();
    _query.value = null;
  }

  void _onSearchChanged(String value) {
    _query.value = value.isEmpty ? null : value;
  }

  Future<void> _onSearchSubmitted(String value) async {
    final trimmed = value.trim();
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) return;

    final number = int.tryParse(trimmed);
    if (number == null) return;

    final section = context.read<SectionProvider>().section;
    final result = await _viewModel.findByNumberAndSection(number, section);

    if (!mounted) return;

    result.when(
      ok: (hymnNumber) {
        if (hymnNumber == null) return;
        _viewModel.updateLastAccessed(hymnNumber.id);
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          constraints: BoxConstraints(
            maxWidth: double.infinity,
            maxHeight: MediaQuery.of(context).size.height,
          ),
          builder: (context) => HymnContentBottomSheet(
            hymnNumber: hymnNumber,
          ),
        );
      },
      error: (_) {},
    );
  }

  @override
  void dispose() {
    _search.dispose();
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          SearchInput(
            controller: _search,
            onReset: _onSearchReset,
            onChanged: _onSearchChanged,
            onSubmitted: _onSearchSubmitted,
            textInputAction: TextInputAction.search,
          ),
          ValueListenableBuilder<String?>(
            valueListenable: _query,
            builder: (context, query, child) {
              if (query != null) {
                return Expanded(
                  child: HymnSearch(query: query),
                );
              }
              return const Expanded(
                child: ContentTabScreen(
                  normalTab: HymnTab(),
                  additionalTab: HymnTabAdditional(),
                  favouritesTab: HymnTabFavourite(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
