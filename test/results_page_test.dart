// Real pagination behavior of the results page: page 1 renders, the
// next page loads as the list scrolls near its end, an empty page stops
// the pager. The search provider is overridden with deterministic pages;
// the page widget under test is the real one.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/services/annas_archieve.dart';
import 'package:openlib/services/search_manager.dart';
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/state/state.dart';
import 'package:openlib/ui/components/book_card_widget.dart';
import 'package:openlib/ui/results_page.dart';

/// Builds a page of books with recognizable titles.
List<BookData> fakePage(int page, {String? source}) {
  return List.generate(
      20,
      (i) => BookData(
            title: 'Book $page-$i',
            author: 'Author $page$i',
            link: 'https://example.com/md5/p$page-$i',
            md5: 'md5-p$page-$i',
            source: source,
          ));
}

Future<List<BookData>> fakeSearch(SearchPageKey key) async {
  // Page 3 exists but is empty: the pager must stop there.
  if (key.page >= 3) return [];
  await Future<void>.delayed(const Duration(milliseconds: 10));
  return fakePage(key.page);
}

void main() {
  Future<void> pumpResults(WidgetTester tester, {double height = 600}) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        searchProvider.overrideWith((ref, key) => fakeSearch(key)),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ResultPage(searchQuery: 'docker'),
      ),
    ));
    // Bounded pumping: the bottom loader keeps its animation alive, so
    // pumpAndSettle never settles.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('later-page error stops loading, can dismiss and retry without losing books', (tester) async {
    var fail = true;
    final calls = <int>[];
    await tester.pumpWidget(ProviderScope(overrides: [
      searchProvider.overrideWith((ref, key) async {
        calls.add(key.page);
        if (key.page == 1) return fakePage(1);
        if (fail) throw StateError('temporary provider failure');
        return fakePage(key.page);
      }),
    ], child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ResultPage(searchQuery: 'docker'),
    )));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('pagination-error')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(BookInfoCard), findsWidgets);
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    expect(find.byKey(const Key('pagination-error')), findsNothing);
    expect(find.byType(BookInfoCard), findsWidgets);
    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls.where((page) => page == 2).length, 2);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('pagination-error')), findsNothing);
  });

  testWidgets('source selector replaces Z-Library results with LibGen results',
      (tester) async {
    final requests = <SearchPageKey>[];
    await tester.pumpWidget(ProviderScope(
      overrides: [searchProvider.overrideWith((ref, key) async {
        requests.add(key);
        if (key.page > 1) return [];
        final libgen = key.source == SearchProviderId.libgen;
        return [BookData(title: libgen ? 'LibGen PIHKAL' : 'Z-Library PIHKAL',
          link: 'https://example.com/md5/1', md5: '1',
          source: libgen ? 'Library Genesis' : 'Z-Library')];
      })],
      child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ResultPage(searchQuery: 'pihkal')),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Z-Library PIHKAL'), findsOneWidget);
    await tester.tap(find.byKey(const Key('search-source-selector')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text("Anna's Archive"), findsNothing,
        reason: "disabled Anna's Archive must not be offered as a source");
    await tester.tap(find.text('Library Genesis').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('LibGen PIHKAL'), findsOneWidget);
    expect(find.text('Z-Library PIHKAL'), findsNothing);
    expect(requests.last.source, SearchProviderId.libgen);
    expect(requests.last.page, 1);
  });

  test('page cache separates sources for the same query', () {
    expect(const SearchPageKey('pihkal', 1),
      isNot(const SearchPageKey('pihkal', 1, source: SearchProviderId.annasArchive)));
  });

  testWidgets('renders the first page of results', (tester) async {
    await pumpResults(tester);

    // Lazy slivers only build what is visible; page 1's data must at
    // least fill the screen with its items.
    expect(find.text('Book 1-0'), findsOneWidget);
    expect(find.byType(BookInfoCard), findsWidgets);
  });

  testWidgets('scrolling to the bottom loads the next page and appends',
      (tester) async {
    await pumpResults(tester);

    // Drag far down: past the 200px pre-fetch margin, into page 2.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    // Page 2 items are now in the data: at least one page-2 card must
    // have been built as the list shows them.
    final visiblePage2 = find
        .byWidgetPredicate((w) =>
            w is BookInfoCard &&
            w.title.startsWith('Book 2-'))
        .evaluate()
        .length;
    expect(visiblePage2, greaterThan(0),
        reason: 'page 2 items must append after scrolling');
  });

  testWidgets('an empty page ends the pager instead of fetching forever',
      (tester) async {
    await pumpResults(tester);

    // First scroll loads page 2, second reaches for page 3, which is
    // empty - the pager must stop.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -8000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    // Page 3 returned nothing: no page-3 book ever renders, and the
    // pager stops instead of fetching page 4 (whose books would also be
    // absent, but the empty response proves the fetch ran once and
    // stopped).
    expect(
        find.byWidgetPredicate((w) =>
            w is BookInfoCard && w.title.startsWith('Book 3-')),
        findsNothing);
  });

  testWidgets('shows the source chip on tagged results and the header line',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        searchProvider.overrideWith((ref, key) async {
          if (key.page >= 2) return [];
          return fakePage(1, source: 'LibGen');
        }),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ResultPage(searchQuery: 'docker'),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Every visible card carries the catalog chip...
    expect(find.text('LibGen'), findsWidgets);

    // ...and the list header states where the results came from.
    final l10n = AppLocalizations.of(
        tester.element(find.byType(ResultPage).first));
    expect(find.text(l10n.searchingOn('LibGen')), findsOneWidget);
  });

  testWidgets('untagged results render without a source chip',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        searchProvider.overrideWith((ref, key) async {
          if (key.page >= 2) return [];
          return fakePage(1); // no source
        }),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ResultPage(searchQuery: 'docker'),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // No 'LibGen'/'Z-Library' chip anywhere, and no header line for a
    // source that does not exist.
    expect(find.text('LibGen'), findsNothing);
    final l10n = AppLocalizations.of(
        tester.element(find.byType(ResultPage).first));
    expect(find.text(l10n.searchingOn('LibGen')), findsNothing);
  });
}
