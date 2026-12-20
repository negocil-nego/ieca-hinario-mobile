import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/_import.dart';

void main() {
  group('HymnMediaService.resolveUrl', () {
    const base = 'https://abc.supabase.co';

    test('vazio ou nulo não tem URL', () {
      expect(HymnMediaService.resolveUrl(null, supabaseUrl: base), isNull);
      expect(HymnMediaService.resolveUrl('  ', supabaseUrl: base), isNull);
    });

    test('URL completo fica igual', () {
      expect(HymnMediaService.resolveUrl('https://x.org/h4.xml', supabaseUrl: base), 'https://x.org/h4.xml');
    });

    test('caminho vira URL público do Storage', () {
      expect(
        HymnMediaService.resolveUrl('/partituras/hino 4.musicxml', supabaseUrl: '$base/'),
        '$base/storage/v1/object/public/partituras/hino%204.musicxml',
      );
    });

    test('caminho sem Supabase configurado não tem URL', () {
      expect(HymnMediaService.resolveUrl('partituras/h4.xml', supabaseUrl: ''), isNull);
    });
  });

  group('HymnNumberMapper com ficheiros', () {
    final group = HymnGroupMapper.empty();

    test('lê file_music_xml, file_mdi e flie_mp3', () {
      final n = HymnNumberMapper.toMapper({
        'id': 4,
        'num': 4,
        'code': '4',
        'label': 'x',
        'type': 'NORMAL',
        'file_music_xml': 'p/4.xml',
        'file_mdi': 'p/4.mid',
        'flie_mp3': ' ',
        'file_music_image': 'p/4.jpeg',
      }, group);
      expect(n.fileMusicXml, 'p/4.xml');
      expect(n.fileMidi, 'p/4.mid');
      expect(n.fileMp3, isNull);
      expect(n.fileMusicImage, 'p/4.jpeg');
      expect(n.hasMedia, isTrue);
    });

    test('sem colunas não tem ficheiros', () {
      final n = HymnNumberMapper.toMapper({'id': 1, 'num': 1, 'code': '1', 'label': 'x'}, group);
      expect(n.hasMedia, isFalse);
    });
  });

  group('HymnMediaService.combine', () {
    const base = 'https://abc.supabase.co';
    const main = HymnMedia(musicXmlUrl: 'https://x.org/4.xml');

    test('sem variações fica só a principal', () {
      expect(HymnMediaService.combine(main, const [], supabaseUrl: base), [main]);
    });

    test('junta as variações pela ordem dada, sem vazias nem repetidas', () {
      final options = HymnMediaService.combine(main, [
        {'file_music_xml': 'p/4b.xml', 'file_mdi': null, 'flie_mp3': ' ', 'file_music_image': null},
        {'file_music_xml': null, 'file_mdi': null, 'flie_mp3': null, 'file_music_image': ''},
        {'file_music_xml': 'https://x.org/4.xml'},
        {'file_mp3': 'p/4.mp3'},
      ], supabaseUrl: base);
      expect(options, [
        main,
        const HymnMedia(musicXmlUrl: '$base/storage/v1/object/public/p/4b.xml'),
        const HymnMedia(mp3Url: '$base/storage/v1/object/public/p/4.mp3'),
      ]);
    });

    test('principal vazia não entra', () {
      final options = HymnMediaService.combine(HymnMedia.empty, [
        {'file_music_image': 'https://x.org/4.png'},
      ]);
      expect(options, [const HymnMedia(imageUrl: 'https://x.org/4.png')]);
    });
  });
}
