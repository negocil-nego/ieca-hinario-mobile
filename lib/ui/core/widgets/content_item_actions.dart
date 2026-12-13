import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:share_plus/share_plus.dart' show SharePlus, ShareParams;

/// Copiar e partilhar uma estrofe, em ícones discretos.
class ContentItemActions extends StatelessWidget {
  final String text;

  const ContentItemActions({super.key, required this.text});

  static void copy(BuildContext context, String text) {
    unawaited(Clipboard.setData(ClipboardData(text: text)));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Texto copiado'), duration: Duration(seconds: 2)));
  }

  static void share(String text, {String? subject}) =>
      SharePlus.instance.share(ShareParams(text: text, subject: subject));

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SmallAction(icon: AppIcon.copy, tooltip: 'Copiar', onPressed: () => copy(context, text)),
        _SmallAction(icon: AppIcon.share, tooltip: 'Partilhar', onPressed: () => share(text)),
      ],
    );
  }
}

class _SmallAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _SmallAction({required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 18, color: AppColors.inkFaint),
    );
  }
}
