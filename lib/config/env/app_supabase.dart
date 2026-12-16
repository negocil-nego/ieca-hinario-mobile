import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_env.dart';

/// Arranque do cliente Supabase.
///
/// Com `DATA_SOURCE=sqlite` (o padrão) o Supabase só serve a partitura e o áudio,
/// por isso não precisa de estar pronto antes do primeiro ecrã: [init] corre em
/// segundo plano e quem o usa espera por [ready]. Assim o arranque a frio não
/// fica à espera do armazenamento da sessão nem dos plugins do Supabase.
final class AppSupabase {
  AppSupabase._();

  static Future<void>? _ready;

  /// Inicia o Supabase uma só vez. Sem credenciais não faz nada.
  static Future<void> init() => _ready ??= _init();

  /// Fica concluído quando o Supabase está pronto (ou quando não há credenciais).
  static Future<void> get ready => init();

  static Future<void> _init() async {
    if (!AppEnv.hasSupabaseCredentials) return;
    try {
      await Supabase.initialize(url: AppEnv.supabaseUrl, publishableKey: AppEnv.supabaseKey);
    } on Exception catch (e) {
      debugPrint('Supabase não iniciou: $e');
      _ready = null; // Deixa tentar de novo no próximo uso.
      rethrow;
    }
  }
}
