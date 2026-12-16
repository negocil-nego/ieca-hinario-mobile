import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(AppIcon.arrowBack), onPressed: () => Navigator.of(context).pop()),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Sobre', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Conheça mais sobre esta aplicação.', style: TextStyle(fontSize: 14, color: AppColors.inkMuted)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(AppIcon.church, size: 20, color: AppColors.inkSoft),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Igreja Evangélica Congregacional de Angola',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Esta aplicação é a transcrição digital do hinário oficial da IECA (Igreja Evangélica Congregacional de Angola), '
                    'contendo uma coleção de hinos, textos bíblicos como litanias, salmos e invocatórias. '
                    'O hinário apresenta estes hinos e textos bíblicos de modo que possa favoritar, '
                    'aceder aos hinos e textos bíblicos que mais tem utilizado ou acedido.',
                    style: TextStyle(fontSize: 14, height: 1.6, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Desenvolvido por',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.inkFaint),
            ),
            const SizedBox(height: 12),
            const _InfoCard(icon: AppIcon.person, label: 'Nome', value: 'Sedrac Lucas Calupeteca'),
            const SizedBox(height: 10),
            const _InfoCard(icon: AppIcon.phone, label: 'Contacto', value: '936269780'),
            const SizedBox(height: 10),
            const _InfoCard(icon: AppIcon.email, label: 'Email', value: 'slcsecrac@gmail.com'),
            const SizedBox(height: 10),
            const _InfoCard(icon: AppIcon.place, label: 'Pastorado', value: 'Nova Vida'),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppColors.inkFaint, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
