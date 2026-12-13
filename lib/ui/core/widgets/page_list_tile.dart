import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Linha de lista: número, título, início do texto, favorito.
class PageListTile extends StatelessWidget {
  final int number;
  final String title;
  final String? subtitle;
  final String? highlightQuery;
  final VoidCallback? onPressed;
  final VoidCallback? onFavorite;
  final bool isFavorite;

  const PageListTile({
    super.key,
    required this.number,
    required this.title,
    this.subtitle,
    this.highlightQuery,
    this.onPressed,
    this.onFavorite,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              NumberBadge(number: number),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      HighlightText(
                        text: subtitle!,
                        query: highlightQuery,
                        style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.inkMuted),
                      ),
                    ],
                  ],
                ),
              ),
              if (onFavorite != null)
                IconButton(
                  tooltip: isFavorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite ? AppIcon.favorite : AppIcon.favoriteBorder,
                    color: isFavorite ? AppColors.primary : AppColors.disabled,
                    size: 22,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Número dentro de um quadrado rosa suave.
class NumberBadge extends StatelessWidget {
  final int number;
  final double size;

  const NumberBadge({super.key, required this.number, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
      child: Text(
        '$number',
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary),
      ),
    );
  }
}

/// Texto com a pesquisa destacada a rosa.
class HighlightText extends StatelessWidget {
  final String text;
  final String? query;
  final TextStyle style;
  final int maxLines;

  const HighlightText({super.key, required this.text, required this.style, this.query, this.maxLines = 2});

  @override
  Widget build(BuildContext context) {
    final q = query?.trim() ?? '';
    if (q.isEmpty) {
      return Text(text, style: style, maxLines: maxLines, overflow: TextOverflow.ellipsis);
    }
    final lower = text.toLowerCase();
    final qLower = q.toLowerCase();
    final spans = <InlineSpan>[];
    var start = 0;
    var idx = lower.indexOf(qLower);
    while (idx != -1) {
      if (idx > start) spans.add(TextSpan(text: text.substring(start, idx)));
      spans.add(
        TextSpan(
          text: text.substring(idx, idx + q.length),
          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
        ),
      );
      start = idx + q.length;
      idx = lower.indexOf(qLower, start);
    }
    if (start < text.length) spans.add(TextSpan(text: text.substring(start)));
    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}
