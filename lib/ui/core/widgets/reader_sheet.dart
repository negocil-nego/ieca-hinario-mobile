import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Abre um ecrã de leitura em painel. O painel ocupa o ecrã todo (o próprio
/// [ReaderSheet] desenha o fundo e deixa a faixa de cima livre), para poder
/// passar a ecrã inteiro sem fechar e voltar a abrir.
Future<void> openReader(BuildContext context, Widget sheet) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    shape: const RoundedRectangleBorder(),
    builder: (_) => sheet,
  );
}

/// Diz aos widgets dentro da leitura se está em ecrã inteiro (por exemplo, para
/// esconder os separadores e mostrar só o conteúdo).
class ReaderFullscreen extends InheritedWidget {
  final bool enabled;

  const ReaderFullscreen({super.key, required this.enabled, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReaderFullscreen>()?.enabled ?? false;

  @override
  bool updateShouldNotify(ReaderFullscreen oldWidget) => enabled != oldWidget.enabled;
}

/// Estrutura comum da leitura: cabeçalho, ferramentas, texto e navegação.
///
/// O botão de ecrã inteiro esconde tudo menos o conteúdo (e a barra de estado);
/// um botão pequeno no canto volta ao normal.
class ReaderSheet extends StatefulWidget {
  final String title;
  final String? subtitle;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onShare;
  final VoidCallback? onCopy;
  final VoidCallback onDecreaseFont;
  final VoidCallback onIncreaseFont;
  final Widget body;
  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  /// Botão extra no cabeçalho, antes do favorito (por exemplo, o idioma do hino).
  final Widget? headerAction;

  /// O item que o botão "Reportar erro" envia.
  final ReportTarget? report;

  const ReaderSheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.isFavorite,
    required this.onFavorite,
    required this.onShare,
    this.onCopy,
    required this.onDecreaseFont,
    required this.onIncreaseFont,
    required this.body,
    required this.hasPrevious,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
    this.headerAction,
    this.report,
  });

  @override
  State<ReaderSheet> createState() => _ReaderSheetState();
}

class _ReaderSheetState extends State<ReaderSheet> {
  // Botões da barra de ferramentas, mais compactos.
  static const double _toolSize = 36;
  static const double _toolIconSize = 18;
  static const double _toolGap = 6;

  bool _fullscreen = false;

  void _setFullscreen(bool value) {
    if (value == _fullscreen) return;
    setState(() => _fullscreen = value);
    unawaited(SystemChrome.setEnabledSystemUIMode(value ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge));
  }

  @override
  void dispose() {
    if (_fullscreen) unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final full = _fullscreen;
    // O painel tira o espaço de cima ao MediaQuery; lê-se a barra de estado da própria vista.
    final topInset = MediaQueryData.fromView(View.of(context)).viewPadding.top;
    const radius = Radius.circular(28);

    final content = Column(
      children: [
        if (!full) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                RoundIconButton(
                  icon: AppIcon.close,
                  tooltip: 'Fechar',
                  size: 40,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
                        Text(
                          widget.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                        ),
                      Text(
                        widget.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (widget.headerAction != null) ...[widget.headerAction!, const SizedBox(width: 8)],
                RoundIconButton(
                  icon: widget.isFavorite ? AppIcon.favorite : AppIcon.favoriteBorder,
                  tooltip: widget.isFavorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                  highlighted: true,
                  size: 40,
                  onPressed: widget.onFavorite,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Row(
              children: [
                _FontSizeControl(onDecrease: widget.onDecreaseFont, onIncrease: widget.onIncreaseFont),
                const SizedBox(width: 8),
                // Em ecrãs estreitos os botões encolhem em vez de transbordar.
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RoundIconButton(
                          icon: Icons.fullscreen_rounded,
                          tooltip: 'Ecrã inteiro',
                          size: _toolSize,
                          iconSize: _toolIconSize,
                          iconColor: AppColors.inkMuted,
                          onPressed: () => _setFullscreen(true),
                        ),
                        if (widget.onCopy != null) ...[
                          const SizedBox(width: _toolGap),
                          RoundIconButton(
                            icon: AppIcon.copy,
                            tooltip: 'Copiar tudo',
                            size: _toolSize,
                            iconSize: _toolIconSize,
                            iconColor: AppColors.inkMuted,
                            onPressed: widget.onCopy,
                          ),
                        ],
                        const SizedBox(width: _toolGap),
                        RoundIconButton(
                          icon: AppIcon.share,
                          tooltip: 'Partilhar',
                          size: _toolSize,
                          iconSize: _toolIconSize,
                          iconColor: AppColors.inkMuted,
                          onPressed: widget.onShare,
                        ),
                        const SizedBox(width: _toolGap),
                        RoundIconButton(
                          icon: AppIcon.report,
                          tooltip: 'Reportar erro',
                          size: _toolSize,
                          iconSize: _toolIconSize,
                          iconColor: AppColors.inkMuted,
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            builder: (_) => ReportErrorSheet(target: widget.report),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        Expanded(child: widget.body),
        if (!full)
          ContentNavButtons(
            hasPrevious: widget.hasPrevious,
            hasNext: widget.hasNext,
            onPrevious: widget.onPrevious,
            onNext: widget.onNext,
          ),
      ],
    );

    return PopScope(
      // Em ecrã inteiro, o "voltar" sai do ecrã inteiro em vez de fechar a leitura.
      canPop: !full,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setFullscreen(false);
      },
      child: ReaderFullscreen(
        enabled: full,
        child: Column(
          children: [
            // Faixa de cima transparente (como antes): tocar nela fecha a leitura.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                height: full ? 0 : topInset,
              ),
            ),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: full ? BorderRadius.zero : const BorderRadius.vertical(top: radius),
                ),
                // Em ecrã inteiro o conteúdo fica abaixo da ilha/entalhe do ecrã.
                padding: EdgeInsets.only(top: full ? topInset : 0),
                child: SafeArea(
                  top: false,
                  child: Stack(
                    children: [
                      // Em ecrã inteiro deixa uma faixa no topo para o botão de sair não tapar o texto.
                      Positioned.fill(top: full ? 52 : 0, child: content),
                      if (full)
                        Positioned(
                          top: 6,
                          right: 16,
                          child: _ExitFullscreenButton(onPressed: () => _setFullscreen(false)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botão discreto, por cima do conteúdo, para sair do ecrã inteiro.
class _ExitFullscreenButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _ExitFullscreenButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Sair do ecrã inteiro',
      child: Material(
        color: AppColors.background.withValues(alpha: 0.92),
        shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
        elevation: 2,
        shadowColor: AppColors.shadow,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: const SizedBox(
            width: 40,
            height: 40,
            child: Icon(Icons.fullscreen_exit_rounded, size: 22, color: AppColors.inkSoft),
          ),
        ),
      ),
    );
  }
}

class _FontSizeControl extends StatelessWidget {
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _FontSizeControl({required this.onDecrease, required this.onIncrease});

  @override
  Widget build(BuildContext context) {
    Widget button(String label, double size, String tooltip, VoidCallback onTap) => Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 36,
          width: 42,
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
            ),
          ),
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button('A−', 13, 'Diminuir texto', onDecrease),
          Container(width: 1, height: 16, color: AppColors.border),
          button('A+', 16, 'Aumentar texto', onIncrease),
        ],
      ),
    );
  }
}

/// Bloco de texto da leitura: etiqueta opcional, ações e texto.
class ReaderBlock extends StatelessWidget {
  final String? label;
  final Color labelColor;
  final String text;
  final double fontSize;
  final bool highlighted;
  final bool emphasized;
  final String? reference;

  const ReaderBlock({
    super.key,
    this.label,
    this.labelColor = AppColors.inkMuted,
    required this.text,
    required this.fontSize,
    this.highlighted = false,
    this.emphasized = false,
    this.reference,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (label != null && label!.isNotEmpty)
                    Text(
                      label!,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: labelColor),
                    ),
                  if (reference != null && reference!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        reference!,
                        style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: AppColors.inkMuted),
                      ),
                    ),
                ],
              ),
            ),
            ContentItemActions(text: text),
          ],
        ),
        const SizedBox(height: 4),
        SelectableText(
          text,
          style: TextStyle(
            fontSize: fontSize,
            height: 1.7,
            color: AppColors.ink,
            fontWeight: emphasized ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );

    if (!highlighted) return content;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 8, 16),
      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(20)),
      child: content,
    );
  }
}

/// Separadores do leitor (por exemplo "Letra" e "Partitura"): pílula rosa
/// suave no activo, sem cor cheia.
class ReaderTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  const ReaderTabs({super.key, required this.labels, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == selected,
                button: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onSelected(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == selected ? AppColors.primarySoft : null,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: i == selected ? FontWeight.w700 : FontWeight.w500,
                        color: i == selected ? AppColors.primary : AppColors.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
