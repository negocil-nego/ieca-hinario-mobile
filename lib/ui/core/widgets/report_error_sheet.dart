import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Painel "Reportar erro": envia o reporte para o Supabase, onde o painel do
/// hinário web o lê e responde. A resposta aparece em "Os meus reportes".
class ReportErrorSheet extends StatefulWidget {
  /// O item aberto no leitor. Sem ele (ou sem Supabase) não há para onde enviar.
  final ReportTarget? target;

  const ReportErrorSheet({super.key, this.target});

  @override
  State<ReportErrorSheet> createState() => _ReportErrorSheetState();
}

class _ReportErrorSheetState extends State<ReportErrorSheet> {
  final _options = [
    'Texto com erro ortográfico',
    'Texto diferente do hinário',
    'Estrofe em falta',
    'Coro em falta',
    'Outro',
  ];

  final _selected = <String>{};
  final _otherController = TextEditingController();
  final _service = ErrorReportService();
  bool _sending = false;

  Future<void> _send() async {
    final otherText = _otherController.text.trim();
    if (_selected.contains('Outro') && otherText.isEmpty) return;
    final target = widget.target;
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 3)));

    if (target == null || !_service.available) {
      say('Não foi possível enviar o reporte nesta versão da app.');
      return;
    }
    setState(() => _sending = true);
    // Mantém a ordem das opções no reporte.
    final reasons = _options.where(_selected.contains).toList();
    final result = await _service.send(target, reasons: reasons, message: otherText);
    if (!mounted) return;
    result.when(
      ok: (_) {
        Navigator.of(context).pop();
        say('Reporte enviado. Obrigado! A resposta aparece em "Os meus reportes", no menu.');
      },
      error: (_) {
        setState(() => _sending = false);
        say('Não foi possível enviar. Verifique a internet e tente de novo.');
      },
    );
  }

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Ponta a ponta: soma o recuo da barra de navegação ao espaço de baixo.
      padding: EdgeInsets.fromLTRB(16, 24, 16, 32 + MediaQuery.viewPaddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text('Reportar erro', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.inkMuted),
                onPressed: () {
                  Navigator.of(context).pop();
                  unawaited(openMyReports(context));
                },
                child: const Text('Os meus reportes', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          if (widget.target != null)
            Text(widget.target!.title, style: const TextStyle(fontSize: 13, color: AppColors.inkMuted)),
          const SizedBox(height: 16),
          ..._options.map((option) {
            final isOther = option == 'Outro';
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CheckboxListTile(
                  title: Text(option, style: const TextStyle(fontSize: 14)),
                  value: _selected.contains(option),
                  activeColor: AppColors.primary,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        _selected.add(option);
                        if (isOther) _otherController.text = '';
                      } else {
                        _selected.remove(option);
                      }
                    });
                  },
                ),
                if (isOther && _selected.contains(option))
                  Padding(
                    padding: const EdgeInsets.only(left: 40, bottom: 8),
                    child: TextField(
                      controller: _otherController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Descreva o erro...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.all(10),
                      ),
                    ),
                  ),
              ],
            );
          }),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _selected.isEmpty || _sending ? null : _send,
              child: Text(_sending ? 'A enviar…' : 'Enviar reporte'),
            ),
          ),
        ],
      ),
    );
  }
}
