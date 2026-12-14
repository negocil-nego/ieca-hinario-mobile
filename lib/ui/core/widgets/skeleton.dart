import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Brilho que atravessa os blocos cinzentos ([SkeletonBone]) dos esqueletos de
/// carregamento. Pára quando o sistema pede para reduzir o movimento.
class SkeletonShimmer extends StatefulWidget {
  final Widget child;

  const SkeletonShimmer({super.key, required this.child});

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shine
        ..stop()
        ..value = 0.5;
    } else if (!_shine.isAnimating) {
      unawaited(_shine.repeat());
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shine,
    child: widget.child,
    builder: (context, child) {
      final x = -1.5 + 3 * _shine.value;
      return ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (rect) => LinearGradient(
          begin: Alignment(x - 0.6, -0.3),
          end: Alignment(x + 0.6, 0.3),
          colors: const [AppColors.skeleton, AppColors.skeletonShine, AppColors.skeleton],
          stops: const [0.3, 0.5, 0.7],
        ).createShader(rect),
        child: child,
      );
    },
  );
}

/// Bloco cinzento arredondado de um esqueleto.
class SkeletonBone extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBone({super.key, this.width, required this.height, this.radius = 6});

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(color: AppColors.skeleton, borderRadius: BorderRadius.circular(radius)),
  );
}

/// Esqueleto do texto de um leitor (letra do hino, litania, salmo, invocação):
/// blocos de estrofe com etiqueta e linhas, e um bloco de refrão/congregação.
class ReaderTextSkeleton extends StatelessWidget {
  const ReaderTextSkeleton({super.key});

  static const _lines = [
    [0.86, 0.62, 0.78, 0.55],
    [0.8, 0.7, 0.9, 0.5],
    [0.74, 0.88, 0.6, 0.68],
  ];

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'A carregar o texto',
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: LayoutBuilder(
        builder: (context, c) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stanza(c.maxWidth, _lines[0]),
            const SizedBox(height: 20),
            // Refrão / congregação: o mesmo fundo rosa suave do texto real.
            DecoratedBox(
              decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(20)),
              child: Padding(padding: const EdgeInsets.all(16), child: _stanza(c.maxWidth - 32, _lines[1])),
            ),
            const SizedBox(height: 20),
            _stanza(c.maxWidth, _lines[2]),
          ],
        ),
      ),
    ),
  );

  Widget _stanza(double width, List<double> lines) => SkeletonShimmer(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SkeletonBone(width: 64, height: 11),
            const Spacer(),
            for (var i = 0; i < 2; i++) ...[
              const SizedBox(width: 14),
              const SkeletonBone(width: 18, height: 18, radius: 5),
            ],
          ],
        ),
        const SizedBox(height: 14),
        for (final f in lines) ...[SkeletonBone(width: width * f, height: 15), const SizedBox(height: 12)],
      ],
    ),
  );
}

/// Esqueleto de uma lista de cartões (litanias, salmos, invocações, pesquisa):
/// número, título, uma linha de texto e o coração.
class ListSkeleton extends StatelessWidget {
  final int count;

  /// Com contorno, como os cartões das listas; sem contorno, como as linhas do Início.
  final bool bordered;

  /// Lista com scroll (ecrãs) ou só uma coluna (dentro de outra lista).
  final bool scrollable;

  const ListSkeleton({super.key, this.count = 7, this.bordered = true, this.scrollable = true});

  static const _widths = [0.55, 0.7, 0.45, 0.62, 0.5, 0.66, 0.4];

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (var i = 0; i < count; i++)
        Padding(
          padding: EdgeInsets.only(bottom: bordered ? 10 : 0),
          child: _row(_widths[i % _widths.length]),
        ),
    ];
    final body = SkeletonShimmer(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
    );
    final content = Semantics(label: 'A carregar', child: body);
    if (!scrollable) return content;
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [content],
    );
  }

  Widget _row(double titleWidth) => Container(
    padding: bordered ? const EdgeInsets.fromLTRB(14, 12, 14, 12) : const EdgeInsets.symmetric(vertical: 10),
    decoration: bordered
        ? BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          )
        : const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.divider)),
          ),
    child: LayoutBuilder(
      builder: (context, c) => Row(
        children: [
          const SkeletonBone(width: 40, height: 40, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBone(width: c.maxWidth * titleWidth, height: 14),
                const SizedBox(height: 8),
                SkeletonBone(width: c.maxWidth * (titleWidth + 0.15).clamp(0, 0.75), height: 11),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SkeletonBone(width: bordered ? 22 : 14, height: bordered ? 20 : 14, radius: 6),
        ],
      ),
    ),
  );
}

/// Esqueleto da grelha de números dos hinos (5 por linha).
class HymnGridSkeleton extends StatelessWidget {
  final int count;

  const HymnGridSkeleton({super.key, this.count = 10});

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
    child: GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 60,
      ),
      itemCount: count,
      itemBuilder: (_, _) => const SkeletonBone(height: 60, radius: 16),
    ),
  );
}

/// Esqueleto dos grupos de hinos: título do grupo e grelha de números.
class HymnGroupsSkeleton extends StatelessWidget {
  const HymnGroupsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.only(bottom: 24),
    children: [
      for (var g = 0; g < 3; g++) ...[
        const SkeletonShimmer(
          child: Row(children: [SkeletonBone(width: 150, height: 14), Spacer(), SkeletonBone(width: 60, height: 11)]),
        ),
        const SizedBox(height: 12),
        const HymnGridSkeleton(),
        const SizedBox(height: 24),
      ],
    ],
  );
}

/// Esqueleto do cartão aleatório do Início: etiqueta, título, trecho e botões.
class RandomCardSkeleton extends StatelessWidget {
  const RandomCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'A carregar',
    child: SkeletonShimmer(
      child: LayoutBuilder(
        builder: (context, c) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                SkeletonBone(width: 70, height: 26, radius: 10),
                SizedBox(width: 10),
                SkeletonBone(width: 110, height: 12),
              ],
            ),
            const SizedBox(height: 18),
            SkeletonBone(width: c.maxWidth * 0.5, height: 20),
            const SizedBox(height: 16),
            for (final f in [0.95, 0.85, 0.9, 0.6]) ...[
              SkeletonBone(width: c.maxWidth * f, height: 13),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 10),
            const Row(
              children: [
                SkeletonBone(width: 124, height: 42, radius: 21),
                SizedBox(width: 10),
                SkeletonBone(width: 92, height: 42, radius: 21),
                Spacer(),
                SkeletonBone(width: 42, height: 42, radius: 21),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
