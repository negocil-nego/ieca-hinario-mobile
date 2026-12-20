import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Separador "Partitura" do leitor do hino.
///
/// 1. Verifica se há internet (a partitura e o áudio estão online).
/// 2. Procura os ficheiros do hino no Supabase e as outras versões da partitura
///    (`tb_hymns_number_sheet_music`).
/// 3. Mostra o leitor de MP3/MIDI e a partitura MusicXML, conforme existirem.
///    Com mais de uma versão, uma secção em cima deixa escolher entre elas.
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

  /// A página avisa (canal `AppReady`) quando a pauta, a imagem ou a capa já
  /// estão à vista; até lá o esqueleto fica por cima da WebView.
  bool _pageReady = false;
  Timer? _readyFallback;

  void _markPageReady() {
    _readyFallback?.cancel();
    if (mounted && !_pageReady) setState(() => _pageReady = true);
  }

  @override
  void dispose() {
    _readyFallback?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  /// Versões da partitura (a principal e as de `tb_hymns_number_sheet_music`).
  List<HymnMedia> _options = const [];
  int _selected = 0;

  /// Muda a cada pedido, para ignorar uma versão que acabe de carregar depois de outra escolhida.
  int _request = 0;

  Future<void> _load() async {
    _readyFallback?.cancel();
    final request = ++_request;
    setState(() {
      _status = _Status.checking;
      _pageReady = false;
      _options = const [];
      _selected = 0;
    });
    if (!await _service.hasInternet()) {
      if (mounted && request == _request) setState(() => _status = _Status.offline);
      return;
    }
    if (!mounted || request != _request) return;
    setState(() => _status = _Status.loading);
    try {
      final options = await _service.findAllFor(widget.hymn);
      if (!mounted || request != _request) return;
      if (options.isEmpty) {
        setState(() => _status = _Status.empty);
        return;
      }
      _options = options;
    } on SupabaseNotConfiguredException {
      if (mounted) setState(() => _status = _Status.notConfigured);
      return;
    } on Exception catch (e) {
      debugPrint('Partitura do hino ${widget.hymn.id}: $e');
      if (mounted) setState(() => _status = _Status.error);
      return;
    }
    await _show(0);
  }

  /// Descarrega e mostra a versão [index] da partitura.
  Future<void> _show(int index) async {
    _readyFallback?.cancel();
    final request = ++_request;
    setState(() {
      _selected = index;
      _status = _Status.loading;
      _pageReady = false;
      _web = null;
    });
    final media = _options[index];
    try {
      final files = await Future.wait<Uint8List?>([
        media.musicXmlUrl == null ? Future.value() : _service.download(media.musicXmlUrl!),
        media.midiUrl == null ? Future.value() : _service.download(media.midiUrl!),
      ]);
      if (!mounted || request != _request) return;
      final html = HymnScoreHtml.build(
        title: 'Hino ${widget.hymn.num}',
        subtitle: _options.length > 1 ? '${widget.hymn.label} · Versão ${index + 1}' : widget.hymn.label,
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
      await controller.addJavaScriptChannel('AppReady', onMessageReceived: (_) => _markPageReady());
      await controller.loadHtmlString(html, baseUrl: 'https://cdn.jsdelivr.net/');
      if (!mounted || request != _request) return;
      // Se a página nunca avisar (por exemplo, a CDN não responde), não fica presa no esqueleto.
      _readyFallback = Timer(const Duration(seconds: 25), _markPageReady);
      setState(() {
        _web = controller;
        _status = _Status.ready;
      });
    } on Exception catch (e) {
      debugPrint('Partitura do hino ${widget.hymn.id}, versão ${index + 1}: $e');
      if (mounted && request == _request) setState(() => _status = _Status.error);
    }
  }

  /// Secção com as versões da partitura; só aparece quando há mais de uma.
  Widget _versions() => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.divider)),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_options.length} versões da partitura',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkMuted),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _options.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  AppFilterChip(
                    label: 'Versão ${i + 1}',
                    selected: i == _selected,
                    onTap: () {
                      if (i != _selected || _status == _Status.error) unawaited(_show(i));
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _retry(String title, String message, IconData icon) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmptyState(title: title, message: message, icon: icon),
          OutlinedButton.icon(
            onPressed: () => unawaited(_options.isEmpty ? _load() : _show(_selected)),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Tentar de novo'),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final body = _body();
    if (_options.length < 2) return body;
    return Column(
      children: [
        _versions(),
        Expanded(child: body),
      ],
    );
  }

  Widget _body() {
    switch (_status) {
      case _Status.checking:
        return const HymnScoreSkeleton(message: 'A verificar a ligação…');
      case _Status.loading:
        return const HymnScoreSkeleton(message: 'A descarregar a partitura…');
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
        return Stack(
          children: [
            Positioned.fill(
              child: WebViewWidget(
                controller: _web!,
                // A partitura faz scroll e zoom por si; não deixa o painel roubar o gesto.
                gestureRecognizers: const {Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new)},
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: _pageReady,
                child: AnimatedOpacity(
                  opacity: _pageReady ? 0 : 1,
                  duration: const Duration(milliseconds: 300),
                  child: const HymnScoreSkeleton(message: 'A preparar a partitura…'),
                ),
              ),
            ),
          ],
        );
    }
  }
}
