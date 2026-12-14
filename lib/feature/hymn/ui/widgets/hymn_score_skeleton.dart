import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Esqueleto do separador "Partitura" enquanto os ficheiros descarregam e a
/// pauta é desenhada: pautas e leitor em cinzento, com um brilho que passa,
/// e uma etiqueta que diz em que passo vai.
class HymnScoreSkeleton extends StatelessWidget {
  final String message;

  const HymnScoreSkeleton({super.key, required this.message});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.background,
    child: Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              const Positioned.fill(child: SkeletonShimmer(child: _Staves())),
              Align(
                alignment: const Alignment(0, -0.1),
                child: _Label(message: message),
              ),
            ],
          ),
        ),
        const SkeletonShimmer(child: _PlayerBones()),
      ],
    ),
  );
}

class _Label extends StatelessWidget {
  final String message;

  const _Label({required this.message});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: AppColors.primaryBorder),
      boxShadow: const [BoxShadow(color: AppColors.primaryShadow, blurRadius: 16, offset: Offset(0, 6))],
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 18, 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Text(
            message,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
          ),
        ],
      ),
    ),
  );
}

/// Três sistemas de pauta (cinco linhas, notas e uma linha de letra).
class _Staves extends StatelessWidget {
  const _Staves();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SkeletonBone(width: 150, height: 14),
        const SizedBox(height: 22),
        for (var i = 0; i < 3; i++) ...[_System(seed: i), const SizedBox(height: 26)],
      ],
    ),
  );
}

class _System extends StatelessWidget {
  final int seed;

  const _System({required this.seed});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth;
      const gap = 8.0;
      // Notas em alturas diferentes, para parecer música e não uma tabela.
      final notes = [for (var k = 0; k < 9; k++) (k * 0.105 + 0.08, ((k * 3 + seed * 2) % 5) * gap / 2)];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: gap * 4 + 6,
            width: w,
            child: Stack(
              children: [
                for (var l = 0; l < 5; l++)
                  Positioned(top: 3 + l * gap, left: 0, right: 0, child: const SkeletonBone(height: 2, radius: 1)),
                for (final m in [0.33, 0.66, 0.995])
                  Positioned(
                    top: 3,
                    left: w * m - 1,
                    child: const SkeletonBone(width: 2, height: gap * 4, radius: 1),
                  ),
                const Positioned(top: 0, left: 0, child: SkeletonBone(width: 14, height: gap * 4 + 6, radius: 4)),
                for (final (x, y) in notes)
                  Positioned(top: y, left: w * x, child: const SkeletonBone(width: 12, height: 9, radius: 5)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final f in [0.12, 0.18, 0.1, 0.2, 0.14]) ...[
                SkeletonBone(width: w * f, height: 9),
                SizedBox(width: w * 0.04),
              ],
            ],
          ),
        ],
      );
    },
  );
}

/// Leitor em baixo: capa, título, progresso e botões.
class _PlayerBones extends StatelessWidget {
  const _PlayerBones();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.divider)),
    ),
    child: const Column(
      children: [
        Row(
          children: [
            SkeletonBone(width: 44, height: 44, radius: 12),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBone(width: 110, height: 13),
                SizedBox(height: 7),
                SkeletonBone(width: 170, height: 10),
              ],
            ),
          ],
        ),
        SizedBox(height: 14),
        Row(
          children: [
            SkeletonBone(width: 78, height: 26, radius: 13),
            SizedBox(width: 8),
            SkeletonBone(width: 78, height: 26, radius: 13),
          ],
        ),
        SizedBox(height: 16),
        SkeletonBone(height: 4, radius: 2),
        SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SkeletonBone(width: 30, height: 30, radius: 15),
            SizedBox(width: 34),
            SkeletonBone(width: 56, height: 56, radius: 28),
            SizedBox(width: 34),
            SkeletonBone(width: 30, height: 30, radius: 15),
          ],
        ),
      ],
    ),
  );
}
