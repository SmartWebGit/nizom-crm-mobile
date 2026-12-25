import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/config/env.dart';

void main() {
  group('Env.resolveFileUrl', () {
    test('returns null for null or empty path', () {
      expect(Env.resolveFileUrl('https://api.nizom.tj', null), isNull);
      expect(Env.resolveFileUrl('https://api.nizom.tj', ''), isNull);
    });

    test('passes absolute http and https URLs through unchanged', () {
      expect(
        Env.resolveFileUrl(
          'https://api.nizom.tj',
          'https://cdn.example.com/a.jpg',
        ),
        'https://cdn.example.com/a.jpg',
      );
      expect(
        Env.resolveFileUrl(
          'https://api.nizom.tj',
          'http://cdn.example.com/a.jpg',
        ),
        'http://cdn.example.com/a.jpg',
      );
    });

    test('returns path unchanged when baseUrl is empty', () {
      expect(Env.resolveFileUrl('', '/uploads/a.png'), '/uploads/a.png');
      expect(Env.resolveFileUrl('', 'uploads/a.png'), 'uploads/a.png');
    });

    test('inserts a separating slash when missing', () {
      expect(
        Env.resolveFileUrl('https://api.nizom.tj', 'uploads/students/812.jpg'),
        'https://api.nizom.tj/uploads/students/812.jpg',
      );
    });

    test('keeps single slash with leading slash on path', () {
      expect(
        Env.resolveFileUrl('https://api.nizom.tj', '/uploads/a.png'),
        'https://api.nizom.tj/uploads/a.png',
      );
    });

    test('avoids duplicate slashes when baseUrl ends with slash', () {
      expect(
        Env.resolveFileUrl('https://api.nizom.tj/', '/uploads/a.png'),
        'https://api.nizom.tj/uploads/a.png',
      );
      expect(
        Env.resolveFileUrl('https://api.nizom.tj/', 'uploads/a.png'),
        'https://api.nizom.tj/uploads/a.png',
      );
    });
  });
}
