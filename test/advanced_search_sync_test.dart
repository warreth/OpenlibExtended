// Regression test for advanced-search field syncing: local typing keeps
// trailing spaces while an external provider reset still clears the field.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/state/state.dart';
import 'package:openlib/ui/search_page.dart';

void main() {
  testWidgets('advanced search preserves spaces and clears on provider reset',
      (tester) async {
    final container = ProviderContainer(
      overrides: [
        activeDownloadsProvider.overrideWith((ref) => Stream.value({})),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SearchPage()),
        ),
      ),
    );
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    await tester.tap(find.text(l10n.advancedSearch));
    await tester.pump();

    Finder field(String label) => find.byWidgetPredicate(
          (widget) =>
              widget is TextField && widget.decoration?.labelText == label,
        );

    final authorField = field(l10n.author);
    await tester.enterText(authorField, 'John ');
    await tester.pump();
    final authorController = tester.widget<TextField>(authorField).controller!;
    expect(container.read(searchAuthorProvider), 'John');
    expect(authorController.text, 'John ',
        reason: 'local edits must keep the typed separator');

    final publisherField = field(l10n.publisher);
    await tester.enterText(publisherField, 'Ace ');
    await tester.pump();
    final publisherController =
        tester.widget<TextField>(publisherField).controller!;
    expect(container.read(searchPublisherProvider), 'Ace');
    expect(publisherController.text, 'Ace ');

    container.read(searchAuthorProvider.notifier).state = '';
    container.read(searchPublisherProvider.notifier).state = '';
    await tester.pump();
    expect(authorController.text, isEmpty);
    expect(publisherController.text, isEmpty);
  });
}
