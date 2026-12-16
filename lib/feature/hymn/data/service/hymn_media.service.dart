import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/_import.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Ficheiros de partitura e áudio de um hino, já com URLs completos.
class HymnMedia {
  final String? musicXmlUrl;
  final String? midiUrl;
  final String? mp3Url;
  final String? imageUrl;

  const HymnMedia({this.musicXmlUrl, this.midiUrl, this.mp3Url, this.imageUrl});

  static const empty = HymnMedia();

  bool get isEmpty => musicXmlUrl == null && midiUrl == null && mp3Url == null && imageUrl == null;
}

/// A app foi compilada sem `SUPABASE_URL`/chave (faltou `--dart-define-from-file=.env`).
class SupabaseNotConfiguredException implements Exception {
  const SupabaseNotConfiguredException();
}

/// Partitura (`file_music_xml`), MIDI (`file_mdi`) e MP3 (`flie_mp3`) dos hinos.
///
/// Os ficheiros vivem na internet e os caminhos vêm sempre do Supabase (pelo id
/// do hino), mesmo em modo SQLite. Para isso a app tem de ser compilada com o
/// `.env` (`--dart-define-from-file=.env`).
///
/// Cada coluna pode ter um URL completo (`https://…`) ou um caminho no Storage
/// público do Supabase no formato `bucket/pasta/ficheiro`.
class HymnMediaService {
  HymnMediaService({http.Client? client, Future<bool> Function()? hasInternet})
    : _client = client ?? http.Client(),
      _hasInternet = hasInternet ?? _lookupInternet;

  final http.Client _client;
  final Future<bool> Function() _hasInternet;

  /// Há ligação à internet (resolve um nome de domínio em até 5 segundos).
  Future<bool> hasInternet() => _hasInternet();

  static Future<bool> _lookupInternet() async {
    final host = AppEnv.supabaseUrl.isNotEmpty ? Uri.parse(AppEnv.supabaseUrl).host : 'cdn.jsdelivr.net';
    try {
      final result = await InternetAddress.lookup(host).timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on Exception {
      // SocketException ou TimeoutException: sem ligação.
      return false;
    }
  }

  /// Ficheiros do hino. Vêm **sempre do Supabase**, mesmo com `DATA_SOURCE=sqlite`;
  /// a linha local só é usada se o Supabase não responder.
  Future<HymnMedia> findFor(HymnsNumber hymn) async {
    var current = hymn;
    if (AppEnv.hasSupabaseCredentials) {
      try {
        await AppSupabase.ready;
        final row = await Supabase.instance.client
            .from('tb_hymns_number')
            .select('file_music_xml, file_mdi, flie_mp3, file_music_image')
            .eq('id', hymn.id)
            .maybeSingle()
            .timeout(const Duration(seconds: 15));
        current = hymn.withMedia(
          fileMusicXml: HymnNumberMapper.fileValue(row?['file_music_xml']),
          fileMidi: HymnNumberMapper.fileValue(row?['file_mdi']),
          fileMp3: HymnNumberMapper.fileValue(row?['flie_mp3']),
          fileMusicImage: HymnNumberMapper.fileValue(row?['file_music_image']),
        );
      } on Exception catch (e) {
        if (!hymn.hasMedia) rethrow;
        debugPrint('Supabase indisponível, a usar os ficheiros locais: $e');
      }
    } else if (!hymn.hasMedia) {
      throw const SupabaseNotConfiguredException();
    }
    return HymnMedia(
      musicXmlUrl: resolveUrl(current.fileMusicXml),
      midiUrl: resolveUrl(current.fileMidi),
      mp3Url: resolveUrl(current.fileMp3),
      imageUrl: resolveUrl(current.fileMusicImage),
    );
  }

  /// URL completo para um valor da tabela (URL ou caminho no Storage).
  @visibleForTesting
  static String? resolveUrl(String? value, {String? supabaseUrl}) {
    final v = value?.trim();
    if (v == null || v.isEmpty) return null;
    if (v.startsWith('http://') || v.startsWith('https://')) return v;
    final base = (supabaseUrl ?? AppEnv.supabaseUrl).replaceAll(RegExp(r'/+$'), '');
    if (base.isEmpty) return null;
    final path = v.replaceAll(RegExp(r'^/+'), '').split('/').map(Uri.encodeComponent).join('/');
    return '$base/storage/v1/object/public/$path';
  }

  /// Descarrega um ficheiro (partitura ou MIDI) para o passar ao visualizador.
  Future<Uint8List> download(String url) async {
    final response = await _client.get(Uri.parse(url)).timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
    }
    return response.bodyBytes;
  }
}
