import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mobile/_import.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Envia os reportes de erro para o Supabase (`tb_error_report`) e lê as
/// respostas do painel do hinário web.
///
/// Não há contas na app: cada telemóvel tem um identificador aleatório
/// guardado no `user.db`, e só vê os reportes com esse identificador
/// (função `my_error_reports`). Ver `supabase/error_reports.sql`.
class ErrorReportService {
  static const _deviceKey = 'report_device_id';

  final IUserDataRepo _userData;

  ErrorReportService({IUserDataRepo? userData}) : _userData = userData ?? UserDataSqliteRepo();

  /// Número de respostas por ler, para o aviso no menu.
  static final unread = ValueNotifier<int>(0);

  bool get available => AppEnv.hasSupabaseCredentials;

  Future<SupabaseClient> _client() async {
    if (!available) throw StateError('Supabase não configurado');
    await AppSupabase.ready;
    return Supabase.instance.client;
  }

  Future<String> _deviceId() async {
    final saved = await _userData.getPref(_deviceKey);
    if (saved != null && saved.isNotEmpty) return saved;
    final id = _uuid();
    await _userData.setPref(_deviceKey, id);
    return id;
  }

  /// UUID v4 aleatório.
  static String _uuid() {
    final r = Random.secure();
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }

  Future<Result<void>> send(ReportTarget target, {required List<String> reasons, String? message}) async {
    try {
      final client = await _client();
      final info = await PackageInfo.fromPlatform();
      final text = message?.trim();
      await client.from('tb_error_report').insert({
        'device_id': await _deviceId(),
        'kind': target.kind.name,
        'item_id': target.itemId,
        'item_title': target.title,
        'section': target.section,
        'reasons': reasons,
        'message': (text == null || text.isEmpty) ? null : text,
        'app_version': '${info.version}+${info.buildNumber}',
      });
      return Result.ok(null);
    } on Exception catch (e) {
      debugPrint('Reporte não enviado: $e');
      return Result.error(e);
    }
  }

  /// Os reportes deste telemóvel, mais recentes primeiro.
  Future<Result<List<ErrorReport>>> mine() async {
    try {
      final client = await _client();
      final rows = await client.rpc<List<dynamic>>('my_error_reports', params: {'p_device_id': await _deviceId()});
      final list = [for (final r in rows) ErrorReport.fromJson(Map<String, dynamic>.from(r as Map))];
      unread.value = list.where((r) => r.hasUnreadReply).length;
      return Result.ok(list);
    } on Exception catch (e) {
      debugPrint('Reportes não carregados: $e');
      return Result.error(e);
    }
  }

  /// Actualiza o número de respostas por ler (sem mostrar erros: é só um aviso).
  Future<void> refreshUnread() async {
    if (!available) return;
    await mine();
  }

  Future<void> markRead() async {
    try {
      final client = await _client();
      await client.rpc<void>('mark_error_reports_read', params: {'p_device_id': await _deviceId()});
      unread.value = 0;
    } on Exception catch (e) {
      debugPrint('Respostas não marcadas como lidas: $e');
    }
  }
}
