// Tests for the responsive cover grid geometry behind the Trending and
// category listing pages (issue #128).

// Flutter imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/ui/components/book_grid.dart';

void main() {
  group('BookGridMetrics', () {
    test('wide windows get more columns than narrow ones', () {
      final phone = BookGridMetrics.forWidth(
          availableWidth: 340, coverSizeScale: 1.0);
      final tablet = BookGridMetrics.forWidth(
          availableWidth: 700, coverSizeScale: 1.0);
      final desktop = BookGridMetrics.forWidth(
          availableWidth: 1200, coverSizeScale: 1.0);

      expect(phone.crossAxisCount, 3);
      expect(tablet.crossAxisCount, greaterThan(phone.crossAxisCount));
      expect(desktop.crossAxisCount, greaterThan(tablet.crossAxisCount));
      expect(phone.coverWidth, 105);
      expect(phone.coverHeight, 145);
      expect(phone.mainAxisExtent, 205);
    });

    test('the cover size scale grows covers and lowers the column count', () {
      final small = BookGridMetrics.forWidth(
          availableWidth: 1000, coverSizeScale: 0.8);
      final normal = BookGridMetrics.forWidth(
          availableWidth: 1000, coverSizeScale: 1.0);
      final large = BookGridMetrics.forWidth(
          availableWidth: 1000, coverSizeScale: 1.8);

      expect(large.coverWidth, greaterThan(normal.coverWidth));
      expect(normal.coverWidth, greaterThan(small.coverWidth));
      expect(large.coverHeight, greaterThan(normal.coverHeight));
      expect(large.mainAxisExtent, greaterThan(normal.mainAxisExtent));
      expect(large.crossAxisCount, lessThan(normal.crossAxisCount));
    });

    test('a cover never exceeds its cell at any width or scale', () {
      for (final width in [280.0, 340.0, 500.0, 733.0, 1000.0, 1440.0]) {
        for (final scale in [0.8, 1.0, 1.25, 1.5, 1.8]) {
          final metrics = BookGridMetrics.forWidth(
              availableWidth: width, coverSizeScale: scale);
          final cell = (width -
                  BookGridMetrics.crossAxisSpacing *
                      (metrics.crossAxisCount - 1)) /
              metrics.crossAxisCount;
          expect(metrics.coverWidth, lessThanOrEqualTo(cell + 1e-9),
              reason: 'width $width scale $scale');
          expect(metrics.coverHeight / metrics.coverWidth,
              closeTo(145 / 105, 1e-9));
          expect(metrics.mainAxisExtent,
              closeTo(metrics.coverHeight + 60, 1e-9));
        }
      }
    });

    test('out-of-range scales are clamped to the slider range', () {
      final low = BookGridMetrics.forWidth(
          availableWidth: 800, coverSizeScale: 0.1);
      final min = BookGridMetrics.forWidth(
          availableWidth: 800, coverSizeScale: BookGridMetrics.minScale);
      final high = BookGridMetrics.forWidth(
          availableWidth: 800, coverSizeScale: 10);
      final max = BookGridMetrics.forWidth(
          availableWidth: 800, coverSizeScale: BookGridMetrics.maxScale);

      expect(low.coverWidth, closeTo(min.coverWidth, 1e-9));
      expect(high.coverWidth, closeTo(max.coverWidth, 1e-9));
    });
  });
}
