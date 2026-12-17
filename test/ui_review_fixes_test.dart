// Regression tests for accessibility and narrow-window fixes found in
// review: empty states scroll in short windows, and grid cells announce
// their title once.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/ui/components/book_grid.dart';
import 'package:openlib/ui/components/ui_kit.dart';

void main() {
  testWidgets('empty state scrolls instead of overflowing in short windows',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              height: 150,
              child: AppEmptyState(
                icon: Icons.menu_book_rounded,
                title: 'No books found',
                message: 'Check your connection and try again.',
                scrollable: true,
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, greaterThan(0));

    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -120));
    await tester.pumpAndSettle();
    final message = find.text('Check your connection and try again.');
    expect(message, findsOneWidget);
    final viewport = tester.getRect(find.byType(SingleChildScrollView));
    expect(tester.getRect(message).bottom, lessThanOrEqualTo(viewport.bottom));
  });

  testWidgets('book grid cell exposes its title once and keeps its tap action',
      (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    final metrics =
        BookGridMetrics.forWidth(availableWidth: 340, coverSizeScale: 1.0);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: metrics.coverWidth,
              height: metrics.mainAxisExtent,
              child: BookGridItem(
                title: 'A',
                coverUrl: '',
                metrics: metrics,
                onTap: () => taps++,
              ),
            ),
          ),
        ),
      ),
    );

    final semantics = tester.getSemantics(find.text('A'));
    expect(semantics.getSemanticsData().label, 'A');
    expect(
      semantics.getSemanticsData().hasAction(SemanticsAction.tap),
      isTrue,
    );
    await tester.tap(find.byType(BookGridItem));
    expect(taps, 1);
    handle.dispose();
  });
}
