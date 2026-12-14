import 'package:material_ui/material_ui.dart';

/// Paleta da app: branco como base, rosa apenas para destaque.
class AppColors {
  AppColors._();

  /// Rosa de destaque: ação principal, item ativo, favorito.
  static const Color primary = Color(0xFFCF3558);

  /// Fundo rosa suave: refrão, ícones, aba ativa.
  static const Color primarySoft = Color(0xFFFDF0F3);

  /// Contorno rosa suave.
  static const Color primaryBorder = Color(0xFFF3D9DF);

  static const Color background = Color(0xFFFFFFFF);

  /// Cinza muito claro para campos e cartões secundários.
  static const Color surfaceMuted = Color(0xFFF6F4F5);
  static const Color border = Color(0xFFECE7E9);
  static const Color divider = Color(0xFFF3F0F1);

  static const Color ink = Color(0xFF1F1A1C);
  static const Color inkSoft = Color(0xFF4A4346);
  static const Color inkMuted = Color(0xFF6E6669);
  static const Color inkFaint = Color(0xFF8A8286);
  static const Color disabled = Color(0xFFB5ADB0);

  /// Blocos do esqueleto de carregamento e o brilho que passa por eles.
  static const Color skeleton = Color(0xFFE2DADD);
  static const Color skeletonShine = Color(0xFFF8F5F6);

  /// Sombra neutra, muito leve.
  static const Color shadow = Color(0x141F1A1C);

  /// Sombra rosada do cartão de destaque.
  static const Color primaryShadow = Color(0x14CF3558);
}
