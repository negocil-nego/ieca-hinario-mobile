import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Splash animada: a pomba do logo entra a voar e pousa no seu lugar no escudo.
///
/// O primeiro quadro é desenhado logo (fundo branco, como o splash nativo), sem
/// esperar pelas imagens: atrasar o primeiro quadro conta como arranque lento na
/// Play Console. Quando as imagens estão prontas, o escudo (sem pomba, 150dp de
/// altura, ao centro, igual ao splash nativo) aparece num fade curto e a pomba voa.
class AnimatedSplashScreen extends StatefulWidget {
  const AnimatedSplashScreen({super.key, required this.onFinished});

  /// Chamado quando a animação termina (por exemplo, para ir para o início).
  final VoidCallback onFinished;

  /// Altura do escudo em dp. Tem de coincidir com as imagens do splash nativo
  /// (assets/splash/*.png, 600px de altura a 4x).
  static const double logoHeight = 150;

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

/// Camadas recortadas do logo (coordenadas no logo original de 384x500).
class _Layer {
  const _Layer(this.asset, this.rect, [this.pivot]);
  final String asset;
  final Rect rect;
  final Offset? pivot;
}

const double _logoW = 384, _logoH = 500;
const String _dir = 'assets/img/splash';
const String _shieldAsset = '$_dir/logo_shield.png';
const _body = _Layer('$_dir/dove_body.png', Rect.fromLTRB(53, 155, 350, 395));
const _wingNear = _Layer('$_dir/dove_wing_near.png', Rect.fromLTRB(27, 250, 190.5, 356.5), Offset(160, 312));
const _wingFar = _Layer('$_dir/dove_wing_far.png', Rect.fromLTRB(192.5, 138, 273, 268.5), Offset(228, 250));

/// Centro aproximado da pomba, usado para rodar e escalar a ave inteira.
const Offset _doveCenter = Offset(200, 275);

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  bool _started = false;
  bool _imagesReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    unawaited(_start());
  }

  Future<void> _start() async {
    final images = [
      _shieldImage(context),
      for (final l in [_body, _wingNear, _wingFar]) AssetImage(l.asset),
    ];
    await Future.wait(images.map((i) => precacheImage(i, context)));
    if (!mounted) return;
    setState(() => _imagesReady = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      // Respeita "remover animações": mostra o logo completo e segue.
      _controller.value = 1;
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (mounted) widget.onFinished();
      return;
    }
    await _controller.forward();
    if (mounted) widget.onFinished();
  }

  /// O escudo vem a 768x1000; descodifica-se só ao tamanho do ecrã (menos
  /// trabalho e memória em aparelhos fracos).
  static ImageProvider _shieldImage(BuildContext context) => ResizeImage.resizeIfNeeded(
    null,
    (AnimatedSplashScreen.logoHeight * MediaQuery.devicePixelRatioOf(context)).ceil(),
    const AssetImage(_shieldAsset),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) => AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => _buildFrame(constraints.biggest, _controller.value),
        ),
      ),
    );
  }

  Widget _buildFrame(Size screen, double t) {
    const double u = AnimatedSplashScreen.logoHeight / _logoH; // dp por unidade do logo
    const Size logo = Size(_logoW * u, _logoH * u);

    // --- Voo (0 → 72% do tempo) -------------------------------------------
    final double fRaw = (t / 0.72).clamp(0.0, 1.0);
    final double p = const Cubic(0.3, 0.55, 0.35, 1).transform(fRaw);
    // Curva de Bézier: entra pelo canto superior esquerdo, faz uma volta para a
    // direita e desce até ao lugar vindo de cima/esquerda (para onde a pomba olha).
    final Offset p0 = Offset(-screen.width * 0.85, -screen.height * 0.62);
    final Offset p1 = Offset(screen.width * 0.45, -screen.height * 0.48);
    final Offset p2 = Offset(-screen.width * 0.42, -screen.height * 0.14);
    const Offset p3 = Offset.zero;
    final Offset pos = _bezier(p0, p1, p2, p3, p);
    final Offset tangent = _bezierTangent(p0, p1, p2, p3, p);
    final double finalHeading = (p3 - p2).direction;
    double heading = tangent.distance < 1e-3 ? 0 : _wrap(tangent.direction - finalHeading);
    heading = (heading * 0.45).clamp(-0.45, 0.45) * (1 - p);

    // Bater de asas: rápido no início, planar nos últimos 25% do voo.
    final double flapAmp = 1 - Curves.easeInOut.transform(((fRaw - 0.62) / 0.3).clamp(0.0, 1.0));
    final double flap = math.sin(fRaw * math.pi * 2 * 6.5) * flapAmp;

    // Perto do ecrã no início (maior), encolhe até ao tamanho do logo.
    double scale = 1 + 1.3 * math.pow(1 - p, 2).toDouble();

    // --- Pouso (72% → 84%): pequeno "assentar" -----------------------------
    final double land = ((t - 0.72) / 0.12).clamp(0.0, 1.0);
    scale += 0.05 * math.sin(math.pi * land);

    // --- Brilho suave atrás do escudo quando a pomba pousa -------------------
    final double glow = ((t - 0.70) / 0.22).clamp(0.0, 1.0);

    // --- Título ---------------------------------------------------------------
    final double title = Curves.easeOut.transform(((t - 0.74) / 0.2).clamp(0.0, 1.0));

    final Widget dove = Transform.translate(
      offset: pos + Offset(0, -4 * flap),
      child: Transform.rotate(
        angle: heading,
        origin: _doveCenter * u - logo.center(Offset.zero),
        child: Transform.scale(
          scale: scale,
          origin: _doveCenter * u - logo.center(Offset.zero),
          child: SizedBox.fromSize(
            size: logo,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _wing(_wingFar, u, 0.34 * flap),
                _wing(_wingNear, u, -0.26 * flap),
                _positioned(_body, u, Image.asset(_body.asset, gaplessPlayback: true)),
              ],
            ),
          ),
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Center(
          child: AnimatedOpacity(
            opacity: _imagesReady ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            child: SizedBox.fromSize(
              size: logo,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (glow > 0 && glow < 1)
                    Transform.scale(
                      scale: 1 + 0.9 * glow,
                      child: Container(
                        width: logo.height,
                        height: logo.height,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primarySoft.withValues(alpha: 1 - glow),
                        ),
                      ),
                    ),
                  Image(image: _shieldImage(context), width: logo.width, height: logo.height, gaplessPlayback: true),
                  Positioned.fill(child: dove),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: screen.height / 2 + logo.height / 2 + 28,
          child: Opacity(
            opacity: title,
            child: Transform.translate(
              offset: Offset(0, 12 * (1 - title)),
              child: const Text(
                'Hinário IECA',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Comfortaa',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _wing(_Layer layer, double u, double angle) {
    final Offset pivot = (layer.pivot! - layer.rect.topLeft) * u;
    return _positioned(
      layer,
      u,
      Transform.rotate(
        angle: angle,
        alignment: Alignment.topLeft,
        origin: pivot,
        child: Image.asset(layer.asset, gaplessPlayback: true),
      ),
    );
  }

  Widget _positioned(_Layer layer, double u, Widget child) {
    return Positioned(
      left: layer.rect.left * u,
      top: layer.rect.top * u,
      width: layer.rect.width * u,
      height: layer.rect.height * u,
      child: child,
    );
  }

  static Offset _bezier(Offset a, Offset b, Offset c, Offset d, double t) {
    final double m = 1 - t;
    return a * (m * m * m) + b * (3 * m * m * t) + c * (3 * m * t * t) + d * (t * t * t);
  }

  static Offset _bezierTangent(Offset a, Offset b, Offset c, Offset d, double t) {
    final double m = 1 - t;
    return (b - a) * (3 * m * m) + (c - b) * (6 * m * t) + (d - c) * (3 * t * t);
  }

  static double _wrap(double a) {
    while (a > math.pi) {
      a -= 2 * math.pi;
    }
    while (a < -math.pi) {
      a += 2 * math.pi;
    }
    return a;
  }
}
