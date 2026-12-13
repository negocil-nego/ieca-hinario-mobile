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
}
