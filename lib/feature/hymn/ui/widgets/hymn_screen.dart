import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

class HymnScreen extends StatefulWidget {
  const HymnScreen({super.key});

  @override
  State<HymnScreen> createState() => _HymnScreenState();
}

class _HymnScreenState extends State<HymnScreen> {
  final _search = TextEditingController();
  final _query = ValueNotifier<String?>(null);
  final _numbers = HymnNumberService();

  /// Ao confirmar um número, abre logo esse hino.
  Future<void> _onSubmitted(String value) async {
    final number = int.tryParse(value.trim());
    if (number == null) return;
    final section = context.read<SectionProvider>().section;
    final result = await _numbers.findByNumberAndSection(number, section);
    if (!mounted) return;
    result.when(
      ok: (hymn) {
        if (hymn != null) unawaited(openHymnReader(context, hymn));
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: [
          SearchInput(
            controller: _search,
            hintText: 'Número ou título do hino',
            textInputAction: TextInputAction.search,
            onReset: () {
              _search.clear();
              _query.value = null;
            },
            onChanged: (v) => _query.value = v.trim().isEmpty ? null : v.trim(),
            onSubmitted: _onSubmitted,
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ValueListenableBuilder<String?>(
              valueListenable: _query,
              builder: (context, query, _) => query != null
                  ? HymnSearch(query: query)
                  : const ContentTabScreen(
                      normalTab: HymnGroupsTab(mode: HymnGridMode.normal),
                      additionalTab: HymnGroupsTab(mode: HymnGridMode.additional),
                      favouritesTab: HymnGroupsTab(mode: HymnGridMode.favourites),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
