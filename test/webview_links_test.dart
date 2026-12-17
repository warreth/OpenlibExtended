// Tests for decoding the download links scraped from the desktop WebView.
// Linux returns the script's JSON string unchanged; Windows (WebView2)
// also JSON-encodes the string result on the method channel.

// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/ui/webview_page.dart';

void main() {
  group('decodeCapturedLinks', () {
    test('reads a plain Linux JSON array', () {
      final raw = jsonEncode([
        'https://a.example/book',
        'https://b.example/book',
      ]);
      expect(decodeCapturedLinks(raw, windows: false), [
        'https://a.example/book',
        'https://b.example/book',
      ]);
    });

    test('unwraps the extra string layer Windows returns', () {
      final raw = jsonEncode(jsonEncode(['https://a.example/book']));
      expect(decodeCapturedLinks(raw, windows: true), [
        'https://a.example/book',
      ]);
    });

    test('keeps commas inside URLs instead of splitting them', () {
      final raw = jsonEncode([
        'https://a.example/book?ids=1,2,3&format=epub',
      ]);
      expect(decodeCapturedLinks(raw, windows: false), [
        'https://a.example/book?ids=1,2,3&format=epub',
      ]);
    });

    test('handles empty, null and malformed values', () {
      expect(decodeCapturedLinks('[]', windows: false), isEmpty);
      expect(decodeCapturedLinks('null', windows: false), isEmpty);
      expect(decodeCapturedLinks('', windows: false), isEmpty);
      expect(decodeCapturedLinks('not json', windows: false), isEmpty);
      expect(
          decodeCapturedLinks(jsonEncode(jsonEncode('not json')),
              windows: true),
          isEmpty);
    });

    test('drops non-string and non-http entries', () {
      final raw = jsonEncode([
        'https://a.example/book',
        'ftp://a.example/book',
        'not a url',
        42,
        null,
      ]);
      expect(decodeCapturedLinks(raw, windows: false), [
        'https://a.example/book',
      ]);
    });

    test('does not double-decode on Linux', () {
      final raw = jsonEncode(jsonEncode(['https://a.example/book']));
      expect(decodeCapturedLinks(raw, windows: false), isEmpty);
    });
  });
}
