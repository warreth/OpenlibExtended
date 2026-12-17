// Flutter imports:
import 'package:flutter/material.dart';
import 'package:openlib/l10n/app_localizations.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:openlib/services/annas_archieve.dart' show BookData;
import 'package:openlib/services/search_manager.dart';
import 'package:openlib/services/network_error.dart';
import 'package:openlib/state/state.dart' as app_state;
import 'package:openlib/ui/book_info_page.dart';
import 'package:openlib/ui/components/book_card_widget.dart';
import 'package:openlib/ui/components/error_widget.dart';
import 'package:openlib/ui/components/page_title_widget.dart';
import 'package:openlib/ui/components/ui_kit.dart';

// Custom extension for String to add the missing capitalizeFirst method
extension StringExtension on String {
  String get capitalizeFirst {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

/// Search results with pagination: the first page loads with the page,
/// and scrolling near the bottom quietly fetches the next one and
/// appends it. Anna's Archive serves 50 results per page.
class ResultPage extends StatefulWidget {
  const ResultPage({super.key, required this.searchQuery});
  final String searchQuery;

  @override
  State<ResultPage> createState() => _SourceSelectionState();
}

class _SourceSelectionState extends State<ResultPage> {
  SearchProviderId? _source;

  @override
  Widget build(BuildContext context) => _SourceResultPage(
        key: ValueKey((widget.searchQuery, _source)),
        searchQuery: widget.searchQuery,
        source: _source,
        onSourceChanged: (source) => setState(() => _source = source),
      );
}

class _SourceResultPage extends ConsumerStatefulWidget {
  const _SourceResultPage({
    super.key,
    required this.searchQuery,
    required this.source,
    required this.onSourceChanged,
  });
  final String searchQuery;
  final SearchProviderId? source;
  final ValueChanged<SearchProviderId?> onSourceChanged;

  @override
  ConsumerState<_SourceResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends ConsumerState<_SourceResultPage> {
  final _scrollController = ScrollController();

  /// Results accumulated across all loaded pages.
  final List<BookData> _books = [];

  /// Pages fully merged into [_books]; the next fetch starts at +1.
  int _loadedPages = 0;
  bool _fetchingNextPage = false;
  Object? _paginationError;
  bool _paginationErrorDismissed = false;

  /// A page that returned nothing stops the pager - there is no page
  /// after the last one, and endless empty fetches would spin forever.
  bool _reachedEnd = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Page 1 may resolve before the first build; merge it the moment it
    // does. Once loaded, the pager owns accumulation from there.
    ref.listenManual(
      app_state.searchProvider(app_state.SearchPageKey(widget.searchQuery, 1,
          source: widget.source)),
      (previous, next) {
        final books = next.valueOrNull;
        if (books != null && _loadedPages == 0) {
          setState(() {
            _books.addAll(books);
            _loadedPages = 1;
            if (books.isEmpty) _reachedEnd = true;
          });
        }
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_fetchingNextPage &&
        !_reachedEnd &&
        _paginationError == null) {
      _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    if (!mounted) return;
    if (_fetchingNextPage) return;
    setState(() {
      _fetchingNextPage = true;
      _paginationError = null;
      _paginationErrorDismissed = false;
    });

    final page = _loadedPages + 1;
    try {
      final nextPage = await ref.read(app_state
          .searchProvider(app_state.SearchPageKey(widget.searchQuery, page,
              source: widget.source))
          .future);

      if (!mounted) return;
      setState(() {
        if (nextPage.isEmpty) {
          _reachedEnd = true;
        } else {
          _books.addAll(nextPage);
          _loadedPages = page;
        }
      });
    } catch (error) {
      if (mounted) setState(() => _paginationError = error);
    } finally {
      if (mounted) setState(() => _fetchingNextPage = false);
    }
  }

  void _retryNextPage() {
    ref.invalidate(app_state.searchProvider(app_state.SearchPageKey(
      widget.searchQuery,
      _loadedPages + 1,
      source: widget.source,
    )));
    _loadNextPage();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    // Page 1 is watched so a fresh query rebuilds everything; deeper
    // pages are read on demand by the pager.
    final firstPage = ref.watch(app_state.searchProvider(
        app_state.SearchPageKey(widget.searchQuery, 1, source: widget.source)));
    final String capitalizedQuery = widget.searchQuery.capitalizeFirst;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.resultsFor(capitalizedQuery)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: DropdownButtonFormField<SearchProviderId>(
              key: const Key('search-source-selector'),
              initialValue: widget.source,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.searchSource,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              hint: Text(l10n.automaticSource),
              items: [
                DropdownMenuItem(
                    value: null, child: Text(l10n.automaticSource)),
                if (isSearchProviderSupported(SearchProviderId.annasArchive))
                  const DropdownMenuItem(
                      value: SearchProviderId.annasArchive,
                      child: Text("Anna's Archive")),
                const DropdownMenuItem(
                    value: SearchProviderId.libgen,
                    child: Text('Library Genesis')),
                const DropdownMenuItem(
                    value: SearchProviderId.zlibrary, child: Text('Z-Library')),
                const DropdownMenuItem(
                    value: SearchProviderId.welib, child: Text('WeLib')),
              ],
              onChanged: widget.onSourceChanged,
            ),
          ),
        ),
      ),
      body: firstPage.when(
        data: (pageOne) {
          if (_books.isNotEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CustomScrollView(
                controller: _scrollController,
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TitleText(l10n.results),
                          if (_books.first.source != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                l10n.searchingOn(_books.first.source!),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverList.builder(
                    itemCount: _books.length,
                    itemBuilder: (context, index) {
                      final i = _books[index];
                      return BookInfoCard(
                        title: i.title,
                        author: i.author ?? l10n.unknown,
                        publisher: i.publisher ?? l10n.unknown,
                        thumbnail: i.thumbnail ?? '',
                        info: i.info ?? '',
                        link: i.link,
                        md5: i.md5,
                        source: i.source,
                        onClick: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (BuildContext context) {
                                return BookInfoPage(url: i.link);
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                  if (_paginationError != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppCard(
                          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                          color: scheme.errorContainer.withValues(alpha: 0.45),
                          borderColor: scheme.error.withValues(alpha: 0.4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!_paginationErrorDismissed)
                                Row(
                                  key: const Key('pagination-error'),
                                  children: [
                                    Expanded(
                                      child: Text(
                                        (_paginationError is NetworkError
                                                ? _paginationError
                                                    as NetworkError
                                                : NetworkError.fromException(
                                                    _paginationError!))
                                            .userMessage,
                                        style: TextStyle(
                                          color: scheme.onSurface,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: l10n.close,
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () => setState(() =>
                                          _paginationErrorDismissed = true),
                                    ),
                                  ],
                                ),
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: TextButton(
                                  onPressed: _retryNextPage,
                                  child: Text(l10n.retry),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (_fetchingNextPage)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: scheme.secondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (!_fetchingNextPage &&
                      !_reachedEnd &&
                      _paginationError == null)
                    const SliverToBoxAdapter(child: SizedBox(height: 54)),
                ],
              ),
            );
          } else {
            return AppEmptyState(
              icon: Icons.search_off_rounded,
              title: l10n.noResultsFound,
              message: l10n.searchResultsEmptyHint,
              scrollable: true,
            );
          }
        },
        error: (error, stackTrace) {
          return CustomErrorWidget(
            error: error,
            stackTrace: stackTrace,
            onRefresh: () {
              setState(() {
                _books.clear();
                _loadedPages = 0;
                _reachedEnd = false;
                _paginationError = null;
                _paginationErrorDismissed = false;
              });
              // ignore: unused_result
              ref.refresh(app_state.searchProvider(app_state.SearchPageKey(
                  widget.searchQuery, 1,
                  source: widget.source)));
            },
          );
        },
        loading: () {
          return Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitleText(l10n.results),
                    const SizedBox(height: 2),
                    // The chain tries LibGen, then Z-Library, then
                    // Anna's Archive - an empty page is not the end.
                    Text(
                      l10n.tryingNextSource,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AppLoadingState(label: l10n.loadingResults),
              ),
            ],
          );
        },
      ),
    );
  }
}
