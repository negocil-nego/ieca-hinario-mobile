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

  const HymnMedia({this.musicXmlUrl, this.midiUrl, this.mp3Url});

  static const empty = HymnMedia();

  bool get isEmpty => musicXmlUrl == null && midiUrl == null && mp3Url == null;
  bool get hasAudio => midiUrl != null || mp3Url != null;
}

/// Partitura (`file_music_xml`), MIDI (`file_mdi`) e MP3 (`flie_mp3`) dos hinos.
///
/// Os ficheiros vivem na internet. Se a linha local (SQLite) ainda não tiver
/// os caminhos, vai buscá-los ao Supabase pelo id do hino, desde que o `.env`
/// tenha `SUPABASE_URL` e a chave.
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
    } catch (_) {
      return false;
    }
  }

  /// Junta os ficheiros do hino: primeiro os da linha local, depois os do Supabase.
  Future<HymnMedia> findFor(HymnsNumber hymn) async {
    var current = hymn;
    if (!current.hasMedia && AppEnv.hasSupabaseCredentials) {
      final row = await Supabase.instance.client
          .from('tb_hymns_number')
          .select('file_music_xml, file_mdi, flie_mp3')
          .eq('id', hymn.id)
          .maybeSingle();
      if (row != null) {
        current = hymn.withMedia(
          fileMusicXml: HymnNumberMapper.fileValue(row['file_music_xml']),
          fileMidi: HymnNumberMapper.fileValue(row['file_mdi']),
          fileMp3: HymnNumberMapper.fileValue(row['flie_mp3']),
        );
      }
    }
    return HymnMedia(
      musicXmlUrl: resolveUrl(current.fileMusicXml),
      midiUrl: resolveUrl(current.fileMidi),
      mp3Url: resolveUrl(current.fileMp3),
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
