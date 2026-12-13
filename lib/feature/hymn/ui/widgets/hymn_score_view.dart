import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Separador "Partitura" do leitor do hino.
///
/// 1. Verifica se há internet (a partitura e o áudio estão online).
/// 2. Procura os ficheiros do hino (SQLite e, se faltarem, Supabase).
/// 3. Mostra o leitor de MP3/MIDI e a partitura MusicXML, conforme existirem.
class HymnScoreView extends StatefulWidget {
  final HymnsNumber hymn;
  final HymnMediaService? service;

  const HymnScoreView({super.key, required this.hymn, this.service});

  @override
  State<HymnScoreView> createState() => _HymnScoreViewState();
}

enum _Status { checking, offline, loading, empty, error, notConfigured, ready }

class _HymnScoreViewState extends State<HymnScoreView> {
  late final HymnMediaService _service = widget.service ?? HymnMediaService();
  _Status _status = _Status.checking;
  WebViewController? _web;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _status = _Status.checking);
    if (!await _service.hasInternet()) {
      if (mounted) setState(() => _status = _Status.offline);
      return;
    }
    if (!mounted) return;
    setState(() => _status = _Status.loading);
    try {
      final media = await _service.findFor(widget.hymn);
      if (media.isEmpty) {
        if (mounted) setState(() => _status = _Status.empty);
        return;
      }
      final files = await Future.wait<Uint8List?>([
        media.musicXmlUrl == null ? Future.value() : _service.download(media.musicXmlUrl!),
        media.midiUrl == null ? Future.value() : _service.download(media.midiUrl!),
      ]);
      final html = HymnScoreHtml.build(
        title: 'Hino ${widget.hymn.num}',
        subtitle: widget.hymn.label,
        musicXml: files[0],
        midi: files[1],
        mp3Url: media.mp3Url,
        imageUrl: media.imageUrl,
      );
      final controller = WebViewController();
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(AppColors.background);
      // Mensagens e erros da página aparecem no log da app (útil em debug).
      await controller.addJavaScriptChannel('AppLog', onMessageReceived: (m) => debugPrint('[partitura] ${m.message}'));
      await controller.loadHtmlString(html, baseUrl: 'https://cdn.jsdelivr.net/');
      if (!mounted) return;
      setState(() {
        _web = controller;
        _status = _Status.ready;
      });
    } on SupabaseNotConfiguredException {
      if (mounted) setState(() => _status = _Status.notConfigured);
    } catch (e) {
      debugPrint('Partitura do hino ${widget.hymn.id}: $e');
      if (mounted) setState(() => _status = _Status.error);
    }
  }

  Widget _retry(String title, String message, IconData icon) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmptyState(title: title, message: message, icon: icon),
          OutlinedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Tentar de novo'),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    switch (_status) {
      case _Status.checking:
      case _Status.loading:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                _status == _Status.checking ? 'A verificar a ligação…' : 'A carregar a partitura…',
                style: const TextStyle(fontSize: 13, color: AppColors.inkMuted),
              ),
            ],
          ),
        );
      case _Status.offline:
        return _retry(
          'Sem internet',
          'A partitura e o áudio precisam de internet. Ligue-se e tente de novo.',
          Icons.wifi_off_rounded,
        );
      case _Status.error:
        return _retry(
          'Não foi possível carregar',
          'Houve um problema ao abrir a partitura ou o áudio deste hino.',
          AppIcon.error,
        );
      case _Status.notConfigured:
        return const Center(
          child: EmptyState(
            title: 'Supabase não configurado',
            message: 'A partitura vem do Supabase. Abra a app com --dart-define-from-file=.env.',
            icon: AppIcon.error,
          ),
        );
      case _Status.empty:
        return const Center(
          child: EmptyState(
            title: 'Sem partitura',
            message: 'Este hino ainda não tem partitura nem áudio.',
            icon: AppIcon.musicNote,
          ),
        );
      case _Status.ready:
        return WebViewWidget(
          controller: _web!,
          // A partitura faz scroll e zoom por si; não deixa o painel roubar o gesto.
          gestureRecognizers: const {Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new)},
        );
    }
  }
}
