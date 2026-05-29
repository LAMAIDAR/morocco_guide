import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:morocco_guide/services/api_service.dart';

void main() {
  group('ApiService.validateImageUpload', () {
    test('accepts supported image formats under size limit', () {
      final bytes = Uint8List.fromList(List<int>.filled(128, 1));

      expect(
        ApiService.validateImageUpload(bytes, fileName: 'photo.jpg'),
        isNull,
      );
      expect(
        ApiService.validateImageUpload(bytes, fileName: 'photo.PNG'),
        isNull,
      );
      expect(
        ApiService.validateImageUpload(bytes, fileName: 'photo.webp'),
        isNull,
      );
    });

    test('rejects empty files', () {
      expect(
        ApiService.validateImageUpload(Uint8List(0), fileName: 'photo.jpg'),
        'Image vide',
      );
    });

    test('rejects unsupported extensions', () {
      final bytes = Uint8List.fromList(List<int>.filled(16, 1));

      expect(
        ApiService.validateImageUpload(bytes, fileName: 'photo.txt'),
        'Format image non supporte',
      );
    });

    test('rejects files larger than 5 MB', () {
      final bytes = Uint8List.fromList(List<int>.filled(5 * 1024 * 1024 + 1, 1));

      expect(
        ApiService.validateImageUpload(bytes, fileName: 'photo.jpg'),
        'Image trop grande (max 5 MB)',
      );
    });
  });
}