import 'package:mobile/_import.dart';

/// O que está a ser reportado: o item aberto no leitor.
class ReportTarget {
  final ContentKind kind;
  final int itemId;
  final String title;
  final String? section;

  const ReportTarget({required this.kind, required this.itemId, required this.title, this.section});
}

/// Estado de um reporte, como o painel do hinário web o grava.
enum ErrorReportStatus {
  novo('Enviado'),
  emAnalise('Em análise'),
  resolvido('Resolvido'),
  rejeitado('Sem alteração');

  final String label;
  const ErrorReportStatus(this.label);

  static ErrorReportStatus parse(String? value) => switch (value) {
    'em_analise' => emAnalise,
    'resolvido' => resolvido,
    'rejeitado' => rejeitado,
    _ => novo,
  };
}

/// Um reporte enviado por este telemóvel, com a resposta do painel (se houver).
class ErrorReport {
  final int id;
  final DateTime createdAt;
  final String? itemTitle;
  final List<String> reasons;
  final String? message;
  final ErrorReportStatus status;
  final String? reply;
  final DateTime? repliedAt;
  final bool replyRead;

  const ErrorReport({
    required this.id,
    required this.createdAt,
    required this.reasons,
    required this.status,
    this.itemTitle,
    this.message,
    this.reply,
    this.repliedAt,
    this.replyRead = false,
  });

  bool get hasUnreadReply => (reply?.isNotEmpty ?? false) && !replyRead;

  factory ErrorReport.fromJson(Map<String, dynamic> json) => ErrorReport(
    id: (json['id'] as num).toInt(),
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    itemTitle: json['item_title'] as String?,
    reasons: [for (final r in (json['reasons'] as List? ?? const [])) r.toString()],
    message: json['message'] as String?,
    status: ErrorReportStatus.parse(json['status'] as String?),
    reply: json['reply'] as String?,
    repliedAt: json['replied_at'] == null ? null : DateTime.parse(json['replied_at'] as String).toLocal(),
    replyRead: json['reply_read_at'] != null,
  );
}
