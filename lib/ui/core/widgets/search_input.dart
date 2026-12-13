import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Campo de pesquisa com fundo cinza claro.
class SearchInput extends StatefulWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final VoidCallback? onReset;
  final String? hintText;
  final TextInputType? keyboardType;

  const SearchInput({
    super.key,
    this.onReset,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.hintText,
    this.keyboardType,
  });

  @override
  State<SearchInput> createState() => _SearchInputState();
}

class _SearchInputState extends State<SearchInput> {
  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onControllerChanged);
  }

  void _onControllerChanged() => setState(() {});

  @override
  void didUpdateWidget(SearchInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: widget.textInputAction,
      keyboardType: widget.keyboardType,
      style: const TextStyle(fontSize: 15, color: AppColors.ink),
      decoration: InputDecoration(
        hintText: widget.hintText ?? 'Procurar…',
        prefixIcon: const Icon(AppIcon.search, color: AppColors.inkMuted, size: 20),
        suffixIcon: (widget.controller?.text.isNotEmpty ?? false)
            ? IconButton(
                icon: const Icon(AppIcon.clear, color: AppColors.inkMuted, size: 20),
                tooltip: 'Limpar',
                onPressed: widget.onReset,
              )
            : null,
      ),
    );
  }
}
