import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Ecrã de boas-vindas: banners que explicam o app.
///
/// Aparece só uma vez, no primeiro arranque, depois da splash.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  /// Chamado em "Começar" ou "Saltar".
  final VoidCallback onFinished;

  static const _prefKey = 'onboarding_done';

  /// true se o utilizador ainda não viu a introdução.
  static Future<bool> shouldShow({IUserDataRepo? userData}) async {
    final repo = userData ?? UserDataSqliteRepo();
    return await repo.getPref(_prefKey) != '1';
  }

  static Future<void> markDone({IUserDataRepo? userData}) =>
      (userData ?? UserDataSqliteRepo()).setPref(_prefKey, '1');

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _Slide {
  const _Slide({required this.title, required this.text, this.icon});
  final String title;
  final String text;

  /// null = mostra o logo da IECA.
  final IconData? icon;
}

const _slides = [
  _Slide(
    title: 'Bem-vindo ao Hinário IECA',
    text: 'Os hinos da Igreja Evangélica Congregacional em Angola, sempre no teu bolso.',
  ),
  _Slide(
    icon: AppIcon.musicNote,
    title: 'Hinos, litanias, salmos e invocações',
    text: 'Tudo num só lugar. Procura pelo número ou pelo título e abre a letra completa.',
  ),
  _Slide(
    icon: AppIcon.language,
    title: 'Em várias línguas',
    text: 'Muda o idioma no botão do topo do ecrã inicial. A tua escolha fica guardada.',
  ),
  _Slide(
    icon: AppIcon.favorite,
    title: 'Favoritos e histórico',
    text: 'Guarda os teus hinos preferidos e continua a ler de onde paraste.',
  ),
];

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == _slides.length - 1;

  void _finish() {
    unawaited(OnboardingScreen.markDone());
    widget.onFinished();
  }

  void _next() {
    if (_isLast) return _finish();
    unawaited(_controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
                child: AnimatedOpacity(
                  opacity: _isLast ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    onPressed: _isLast ? null : _finish,
                    style: TextButton.styleFrom(foregroundColor: AppColors.inkMuted),
                    child: const Text('Saltar'),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _SlideView(slide: _slides[i]),
              ),
            ),
            _Dots(count: _slides.length, active: _page),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _next,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  child: Text(_isLast ? 'Começar' : 'Seguinte'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bannerSize = (constraints.maxHeight * 0.5).clamp(160.0, 300.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Banner(size: bannerSize, icon: slide.icon),
                const SizedBox(height: 32),
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 21, height: 1.25, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
                const SizedBox(height: 12),
                Text(
                  slide.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14.5, height: 1.55, color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Ilustração do banner: círculo rosa suave com o logo ou um ícone.
class _Banner extends StatelessWidget {
  const _Banner({required this.size, this.icon});
  final double size;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primarySoft),
          ),
          Positioned(
            top: size * 0.08,
            right: size * 0.06,
            child: _Bubble(size: size * 0.12),
          ),
          Positioned(
            bottom: size * 0.1,
            left: size * 0.04,
            child: _Bubble(size: size * 0.08),
          ),
          if (icon == null)
            Image.asset(AppAsset.logo, height: size * 0.62)
          else
            Container(
              width: size * 0.5,
              height: size * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background,
                border: Border.all(color: AppColors.primaryBorder),
                boxShadow: const [BoxShadow(color: AppColors.primaryShadow, blurRadius: 24, offset: Offset(0, 8))],
              ),
              child: Icon(icon, size: size * 0.22, color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.background,
        border: Border.all(color: AppColors.primaryBorder, width: 2),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});
  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == active ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == active ? AppColors.primary : AppColors.primaryBorder,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
