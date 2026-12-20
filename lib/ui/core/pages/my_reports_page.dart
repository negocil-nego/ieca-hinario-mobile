import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Abre "Os meus reportes".
Future<void> openMyReports(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MyReportsPage()));

/// Reportes de erro enviados deste telemóvel, com o estado e a resposta do painel.
class MyReportsPage extends StatefulWidget {
  const MyReportsPage({super.key});

  @override
  State<MyReportsPage> createState() => _MyReportsPageState();
}

class _MyReportsPageState extends State<MyReportsPage> {
  final _service = ErrorReportService();
  late Future<Result<List<ErrorReport>>> _reports = _load();

  Future<Result<List<ErrorReport>>> _load() async {
    final result = await _service.mine();
    // Ao abrir a página, as respostas contam como lidas (o destaque fica até sair).
    result.when(
      ok: (list) {
        if (list.any((r) => r.hasUnreadReply)) unawaited(_service.markRead());
      },
      error: (_) {},
    );
    return result;
  }

  void _retry() => setState(() => _reports = _load());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(AppIcon.arrowBack), onPressed: () => Navigator.of(context).pop()),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Os meus reportes', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text(
                    'Os erros que reportou e a resposta da equipa do hinário.',
                    style: TextStyle(fontSize: 14, color: AppColors.inkMuted),
                  ),
                ],
              ),
            ),
            Expanded(
              child: !_service.available
                  ? const _Message(text: 'Os reportes não estão disponíveis nesta versão da app.')
                  : FutureBuilder<Result<List<ErrorReport>>>(
                      future: _reports,
                      builder: (context, snapshot) {
                        final result = snapshot.data;
                        if (result == null) return const ListSkeleton(count: 4);
                        return result.when(
                          ok: (list) => list.isEmpty
                              ? const _Message(
                                  text: 'Ainda não enviou nenhum reporte. Use o botão de reportar erro no leitor.',
                                )
                              : RefreshIndicator(
                                  color: AppColors.primary,
                                  onRefresh: () async => _retry(),
                                  child: ListView.separated(
                                    padding: EdgeInsets.fromLTRB(
                                      20,
                                      4,
                                      20,
                                      20 + MediaQuery.viewPaddingOf(context).bottom,
                                    ),
                                    itemCount: list.length,
                                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                                    itemBuilder: (_, i) => _ReportCard(report: list[i]),
                                  ),
                                ),
                          error: (_) => _Message(
                            text: 'Não foi possível carregar os reportes. Verifique a internet.',
                            action: TextButton(onPressed: _retry, child: const Text('Tentar de novo')),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  final Widget? action;

  const _Message({required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.inkMuted),
            ),
            if (action != null) ...[const SizedBox(height: 8), action!],
          ],
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final ErrorReport report;

  const _ReportCard({required this.report});

  static String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final r = report;
    final reasons = r.reasons.where((x) => x != 'Outro').join(', ');
    final active = r.status == ErrorReportStatus.resolvido || r.hasUnreadReply;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: r.hasUnreadReply ? AppColors.primaryBorder : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.itemTitle ?? 'Reporte',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: active ? AppColors.primarySoft : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  r.status.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: active ? AppColors.primary : AppColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(_date(r.createdAt), style: const TextStyle(fontSize: 12, color: AppColors.inkFaint)),
          if (reasons.isNotEmpty || (r.message?.isNotEmpty ?? false)) ...[
            const SizedBox(height: 8),
            Text(
              [reasons, if (r.message?.isNotEmpty ?? false) '"${r.message}"'].where((x) => x.isNotEmpty).join(' · '),
              style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
            ),
          ],
          if (r.reply?.isNotEmpty ?? false) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.repliedAt != null ? 'Resposta · ${_date(r.repliedAt!)}' : 'Resposta',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(r.reply!, style: const TextStyle(fontSize: 14, color: AppColors.ink)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
