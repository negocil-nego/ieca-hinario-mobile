import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

class BulletItem extends StatelessWidget {
  final String title;
  final String description;

  const BulletItem({super.key, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          width: 8,
          height: 8,
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.ink),
              ),
              const SizedBox(height: 4),
              Text(description, style: const TextStyle(fontSize: 13, color: AppColors.inkMuted, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}
