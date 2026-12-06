import 'package:bedengan_mobile/core/constants/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiConfig.resolveImageUrl', () {
    test('mengembalikan URL Cloudinary https apa adanya', () {
      const cloudinaryUrl =
          'https://res.cloudinary.com/demo/image/upload/v123/tenda.jpg';
      expect(ApiConfig.resolveImageUrl(cloudinaryUrl), equals(cloudinaryUrl));
    });

    test('mengembalikan URL http penuh apa adanya', () {
      const httpUrl = 'http://cdn.example.com/images/ground.png';
      expect(ApiConfig.resolveImageUrl(httpUrl), equals(httpUrl));
    });

    test('menggabungkan path relatif berawalan / dengan baseImageUrl tanpa /api',
        () {
      final resolved = ApiConfig.resolveImageUrl('/uploads/catalogs/foto.jpg');
      expect(resolved, equals('${ApiConfig.baseImageUrl}/uploads/catalogs/foto.jpg'));
      expect(resolved.contains('/api/uploads'), isFalse);
    });

    test('menggabungkan path relatif tanpa / dengan baseImageUrl', () {
      final resolved = ApiConfig.resolveImageUrl('uploads/maps/denah.png');
      expect(resolved, equals('${ApiConfig.baseImageUrl}/uploads/maps/denah.png'));
      expect(resolved.contains('/api/uploads'), isFalse);
    });

    test('mengembalikan string kosong untuk null, string kosong, atau spasi', () {
      expect(ApiConfig.resolveImageUrl(null), isEmpty);
      expect(ApiConfig.resolveImageUrl(''), isEmpty);
      expect(ApiConfig.resolveImageUrl('   '), isEmpty);
      expect(ApiConfig.resolveImageUrl('null'), isEmpty);
      expect(ApiConfig.resolveImageUrl('undefined'), isEmpty);
      expect(ApiConfig.resolveImageUrl('https://'), isEmpty);
    });

    test('mengonversi URL protocol-relative (//...) ke https', () {
      expect(
        ApiConfig.resolveImageUrl('//res.cloudinary.com/demo/sample.jpg'),
        equals('https://res.cloudinary.com/demo/sample.jpg'),
      );
    });

    test('baseImageUrl menghapus akhiran /api dari baseUrl', () {
      expect(ApiConfig.baseImageUrl.endsWith('/api'), isFalse);
      expect(ApiConfig.chatEndpoint, equals('${ApiConfig.baseUrl}/chat'));
      expect(
        ApiConfig.chatHistoryEndpoint('sess_123'),
        equals('${ApiConfig.baseUrl}/chat/history/sess_123'),
      );
    });
  });
}
