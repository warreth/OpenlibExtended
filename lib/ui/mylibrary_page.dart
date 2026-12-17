// Flutter imports:
import 'package:flutter/material.dart';
import 'package:openlib/l10n/app_localizations.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:openlib/services/files.dart' show syncLibraryWithDisk;
import 'package:openlib/services/library_organization.dart';
import 'package:openlib/services/platform_utils.dart';
import 'package:openlib/state/state.dart';
import 'package:openlib/ui/components/active_downloads_widget.dart';
import 'package:openlib/ui/components/book_card_widget.dart';
import 'package:openlib/ui/components/book_manage_sheet.dart';
import 'package:openlib/ui/components/error_widget.dart';
import 'package:openlib/ui/components/page_title_widget.dart';
import 'package:openlib/ui/components/ui_kit.dart';
import 'package:openlib/ui/mybook_page.dart';

class MyLibraryPage extends ConsumerStatefulWidget {
  const MyLibraryPage({super.key});

  @override
  ConsumerState<MyLibraryPage> createState() => _MyLibraryPageState();
}

class _MyLibraryPageState extends ConsumerState<MyLibraryPage> {
  bool _isRefreshing = false;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  bool _hasTriggeredRefresh = false;

  static const _sortPrefKey = 'librarySortMode';

  @override
  void initState() {
    super.initState();
    _restoreSortMode();
    // On desktop, listen for scroll to bottom to trigger refresh
    if (PlatformUtils.isDesktop) {
      _scrollController.addListener(_onScroll);
    }
  }

  /// Loads the persisted sort mode; unknown values fall back to the default.
  Future<void> _restoreSortMode() async {
    try {
      final stored = await dataBase.getPreference(_sortPrefKey);
      if (stored is String) {
        ref.read(librarySortModeProvider.notifier).state =
            LibrarySortMode.fromKey(stored);
      }
    } catch (_) {
      // Not saved yet: default is already in place.
    }
  }

  Future<void> _persistSortMode(LibrarySortMode mode) async {
    ref.read(librarySortModeProvider.notifier).state = mode;
    await dataBase.savePreference(_sortPrefKey, mode.key);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Trigger refresh when scrolled to bottom on desktop
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 50) {
      if (!_hasTriggeredRefresh && !_isRefreshing) {
        _hasTriggeredRefresh = true;
        _refreshLibrary();
      }
    } else {
      _hasTriggeredRefresh = false;
    }
  }

  Future<void> _refreshLibrary() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    try {
      // Sync library with disk (remove missing files, add new ones)
      await syncLibraryWithDisk();
      // Invalidate the provider to force UI refresh
      ref.invalidate(myLibraryProvider);
      ref.invalidate(libraryBooksProvider);
      ref.invalidate(libraryTagsProvider);
      await Future.delayed(const Duration(milliseconds: 300));
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  // Builds the title row with sort button and optional refresh for desktop
  Widget _buildTitleWithRefresh(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final sortMode = ref.watch(librarySortModeProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: TitleText(l10n.navMyLibrary)),
          Row(
            children: [
              PopupMenuButton<LibrarySortMode>(
                tooltip: l10n.sortLibrary,
                icon: Icon(
                  Icons.sort_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                initialValue: sortMode,
                onSelected: _persistSortMode,
                itemBuilder: (BuildContext context) => [
                  for (final mode in LibrarySortMode.values)
                    PopupMenuItem(
                      value: mode,
                      child: Row(
                        children: [
                          if (mode == sortMode)
                            Icon(Icons.check_rounded,
                                size: 18, color: scheme.secondary)
                          else
                            const SizedBox(width: 18),
                          const SizedBox(width: 8),
                          Text(mode.label),
                        ],
                      ),
                    ),
                ],
              ),
              if (PlatformUtils.isDesktop)
                IconButton(
                  onPressed: _isRefreshing ? null : _refreshLibrary,
                  tooltip: l10n.syncLibraryTooltip,
                  icon: _isRefreshing
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: scheme.secondary,
                          ),
                        )
                      : Icon(
                          Icons.sync_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Metadata search box: filters the library by title, author,
  /// publisher or the info line (year, language) as you type.
  Widget _buildSearchField(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = ref.watch(librarySearchQueryProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
      child: TextField(
        controller: _searchController,
        showCursor: true,
        cursorColor: Theme.of(context).colorScheme.secondary,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          isDense: true,
          hintText: l10n.searchLibraryHint,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  tooltip: l10n.clearSearchTooltip,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(librarySearchQueryProvider.notifier).state = '';
                  },
                )
              : null,
        ),
        onChanged: (value) =>
            ref.read(librarySearchQueryProvider.notifier).state = value,
      ),
    );
  }

  /// The horizontal filter row: reading-status chips followed by tag chips.
  Widget _buildFilterChips(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tagFilter = ref.watch(libraryTagFilterProvider);
    final statusFilter = ref.watch(libraryStatusFilterProvider);
    final allTags =
        ref.watch(libraryTagsProvider).valueOrNull ?? const <String>{};

    Widget statusChip(String label, ReadingStatus? value) {
      final selected = statusFilter == value;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: FilterChip(
          label: Text(label),
          selected: selected,
          showCheckmark: false,
          onSelected: (_) {
            ref.read(libraryStatusFilterProvider.notifier).state =
                selected ? null : value;
          },
        ),
      );
    }

    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        children: [
          statusChip(l10n.statusUnread, ReadingStatus.unread),
          statusChip(l10n.statusInProgress, ReadingStatus.inProgress),
          statusChip(l10n.statusCompleted, ReadingStatus.completed),
          for (final tag in allTags)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(tag),
                avatar: Icon(
                  Icons.label_outline_rounded,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                selected: tagFilter.contains(tag),
                showCheckmark: false,
                onSelected: (selected) {
                  final next = Set<String>.of(tagFilter);
                  selected ? next.add(tag) : next.remove(tag);
                  ref.read(libraryTagFilterProvider.notifier).state = next;
                },
              ),
            ),
        ],
      ),
    );
  }

  void _openBookSheet(LibraryBook item) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return BookManageSheet(
          bookId: item.id,
          fileName: item.book.getFileName(),
          title: item.title,
          initialStatus: item.status,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final libraryBooks = ref.watch(libraryBooksProvider);
    return Column(
      children: [
        const SizedBox(height: 10),
        _buildTitleWithRefresh(context),
        Expanded(
          child: libraryBooks.when(
            data: (data) {
              final organized = ref.watch(organizedLibraryProvider);
              final anyFilterActive =
                  ref.watch(libraryTagFilterProvider).isNotEmpty ||
                      ref.watch(libraryStatusFilterProvider) != null ||
                      ref.watch(librarySearchQueryProvider).trim().isNotEmpty;
              if (data.isNotEmpty) {
                return RefreshIndicator(
                  onRefresh: () => _refreshLibrary(),
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: <Widget>[
                      const SliverToBoxAdapter(child: ActiveDownloadsWidget()),
                      SliverToBoxAdapter(
                        child: _buildSearchField(context),
                      ),
                      if (data.length > 1 || anyFilterActive)
                        SliverToBoxAdapter(
                          child: _buildFilterChips(context),
                        ),
                      if (organized.isEmpty && anyFilterActive)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 16),
                            child: AppEmptyState(
                              icon: Icons.filter_alt_off_rounded,
                              title: l10n.noBooksMatchFilters,
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate(organized
                                .map((i) => BookInfoCard(
                                      title: i.title,
                                      author: i.author,
                                      publisher: i.book.publisher ?? "",
                                      thumbnail: i.book.thumbnail,
                                      info: i.book.info,
                                      link: i.book.link,
                                      onClick: () {
                                        Navigator.push(context,
                                            MaterialPageRoute(builder:
                                                (BuildContext context) {
                                          return BookPage(id: i.id);
                                        }));
                                      },
                                      onLongPress: () => _openBookSheet(i),
                                    ))
                                .toList()),
                          ),
                        ),
                      // Add scroll-to-refresh hint for desktop
                      if (PlatformUtils.isDesktop)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Center(
                              child: _isRefreshing
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: scheme.secondary,
                                      ),
                                    )
                                  : Text(
                                      l10n.scrollToSyncHint,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              } else {
                return RefreshIndicator(
                  onRefresh: () => _refreshLibrary(),
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height * 0.7,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const ActiveDownloadsWidget(),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: AppEmptyState(
                              icon: Icons.local_library_outlined,
                              title: l10n.myLibraryEmptyTitle,
                              message: l10n.myLibraryEmptyMessage,
                              action: PlatformUtils.isDesktop
                                  ? OutlinedButton.icon(
                                      onPressed: _isRefreshing
                                          ? null
                                          : _refreshLibrary,
                                      icon: _isRefreshing
                                          ? SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: scheme.secondary,
                                              ),
                                            )
                                          : const Icon(Icons.refresh_rounded,
                                              size: 18),
                                      label: Text(l10n.refreshLibraryTooltip),
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
            },
            error: (error, _) {
              return CustomErrorWidget(
                  error: error, stackTrace: StackTrace.empty);
            },
            loading: () {
              return const AppLoadingState();
            },
          ),
        ),
      ],
    );
  }
}
