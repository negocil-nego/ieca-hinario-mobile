import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// FutureBuilder para listas com estados de carregamento, vazio e erro.
class SectionFutureBuilder<T> extends StatelessWidget {
  final Future<Result<List<T>>>? future;
  final Object? keyValue;
  final Widget Function(BuildContext, List<T>) builder;
  final Widget? empty;

  /// Esqueleto enquanto carrega; por omissão, uma lista de cartões.
  final Widget? loading;

  const SectionFutureBuilder({
    super.key,
    required this.future,
    this.keyValue,
    required this.builder,
    this.empty,
    this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Result<List<T>>>(
      key: keyValue != null ? ValueKey(keyValue) : null,
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return loading ?? const ListSkeleton();
        }
        final result = snapshot.data;
        if (result == null) return empty ?? const EmptyState();
        return result.when(
          ok: (data) => data.isEmpty ? (empty ?? const EmptyState()) : builder(context, data),
          error: (error) => const EmptyState(
            title: 'Não foi possível carregar',
            message: 'Verifique a ligação e tente de novo.',
            icon: AppIcon.error,
          ),
        );
      },
    );
  }
}

/// Mensagem simples para listas vazias.
class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const EmptyState({
    super.key,
    this.title = 'Nada encontrado',
    this.message = 'Tente outra pesquisa ou mude o idioma do hinário.',
    this.icon = AppIcon.search,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.ink),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
