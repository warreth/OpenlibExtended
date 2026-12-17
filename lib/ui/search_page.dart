// Flutter imports:
import 'package:flutter/material.dart';
import 'package:openlib/l10n/app_localizations.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

// Project imports:
import 'package:openlib/services/database.dart';
import 'package:openlib/ui/components/active_downloads_widget.dart';
import 'package:openlib/ui/components/page_title_widget.dart';
import 'package:openlib/ui/components/ui_kit.dart';
import 'package:openlib/ui/results_page.dart';
import 'components/snack_bar_widget.dart';
// Import the new API Service (adjust path as necessary)
import 'package:openlib/services/google_suggest_api.dart';

import 'package:openlib/state/state.dart'
    show
        searchAuthorProvider,
        searchPublisherProvider,
        searchQueryProvider,
        selectedTypeState,
        selectedSortState,
        selectedFileTypeState,
        selectedLanguageState,
        selectedYearState,
        typeValues,
        fileType,
        sortValues,
        languageValues,
        yearValues,
        enableFiltersState;

// ====================================================================
// Suggestion Providers (New)
// ====================================================================

// Provider to hold the list of suggestions
final searchSuggestionProvider = StateProvider<List<String>>((ref) => []);
// Provider to show/hide the loading indicator
final suggestionsLoadingProvider = StateProvider<bool>((ref) => false);

// ====================================================================
// SearchPage Implementation (Stateful Conversion for API & Debounce)
// ====================================================================

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  Timer? _debounce;
  late final TextEditingController _searchController;
  final TextEditingController _advancedController = TextEditingController();
  final GoogleSuggestApi _apiService = GoogleSuggestApi();

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: ref.read(searchQueryProvider));

    ref.listenManual(searchQueryProvider, (previous, next) {
      if (_searchController.text != next) {
        _searchController.text = next;
        _searchController.selection =
            TextSelection.fromPosition(TextPosition(offset: next.length));
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _advancedController.dispose();
    super.dispose();
  }

  Future<void> _fetchSuggestions(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      ref.read(searchSuggestionProvider.notifier).state = [];
      return;
    }

    ref.read(suggestionsLoadingProvider.notifier).state = true;

    final realSuggestions = await _apiService.fetchSuggestions(cleanQuery);

    ref.read(searchSuggestionProvider.notifier).state = realSuggestions;
    ref.read(suggestionsLoadingProvider.notifier).state = false;
  }

  void _onSearchQueryChanged(String value) {
    ref.read(searchQueryProvider.notifier).state = value;

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _fetchSuggestions(value);
    });
  }

  void onSubmit(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final searchQuery = ref.read(searchQueryProvider);
    if (searchQuery.trim().isNotEmpty) {
      ref.read(searchSuggestionProvider.notifier).state = [];
      ref.read(enableFiltersState.notifier).state = true;
      Navigator.push(context,
          MaterialPageRoute(builder: (BuildContext context) {
        return ResultPage(searchQuery: searchQuery.trim());
      }));
    } else {
      showSnackBar(context: context, message: l10n.searchEmptyQuery);
    }
  }

  void _clearFilters() {
    ref.read(selectedTypeState.notifier).state = 'All';
    ref.read(selectedSortState.notifier).state = 'Most Relevant';
    ref.read(selectedFileTypeState.notifier).state = 'All';
    ref.read(selectedLanguageState.notifier).state = 'All';
    ref.read(selectedYearState.notifier).state = 'All';
    ref.read(searchAuthorProvider.notifier).state = '';
    ref.read(searchPublisherProvider.notifier).state = '';
    MyLibraryDb.instance.savePreference('filterType', 'All');
    MyLibraryDb.instance.savePreference('filterSort', 'Most Relevant');
    MyLibraryDb.instance.savePreference('filterFileType', 'All');
    MyLibraryDb.instance.savePreference('filterLanguage', 'All');
    MyLibraryDb.instance.savePreference('filterYear', 'All');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final dropdownTypeValue = ref.watch(selectedTypeState);
    final dropdownSortValue = ref.watch(selectedSortState);
    final dropDownFileTypeValue = ref.watch(selectedFileTypeState);
    final dropdownLanguageValue = ref.watch(selectedLanguageState);
    final dropdownYearValue = ref.watch(selectedYearState);

    final suggestions = ref.watch(searchSuggestionProvider);
    final isLoadingSuggestions = ref.watch(suggestionsLoadingProvider);

    final hasActiveFilters = dropdownTypeValue != 'All' ||
        dropdownSortValue != 'Most Relevant' ||
        dropDownFileTypeValue != 'All' ||
        dropdownLanguageValue != 'All' ||
        dropdownYearValue != 'All' ||
        ref.watch(searchAuthorProvider).isNotEmpty ||
        ref.watch(searchPublisherProvider).isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TitleText(l10n.navSearch),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ActiveDownloadsWidget(),
                      // Search Input Field
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: TextField(
                          controller: _searchController,
                          showCursor: true,
                          cursorColor: scheme.secondary,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: IconButton(
                              tooltip: l10n.navSearch,
                              icon: isLoadingSuggestions
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.0,
                                        color: scheme.secondary,
                                      ),
                                    )
                                  : const Icon(Icons.arrow_forward_rounded),
                              onPressed: () => onSubmit(context),
                            ),
                            hintText: l10n.searchHint,
                            labelText: l10n.navSearch,
                          ),
                          onSubmitted: (String value) => onSubmit(context),
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                          onChanged: _onSearchQueryChanged,
                        ),
                      ),

                      // --- Suggestions List (NEW) ---
                      if (suggestions.isNotEmpty &&
                          _searchController.text.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: AppCard(
                            padding: EdgeInsets.zero,
                            borderRadius: 14,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 260),
                              child: ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemCount: suggestions.length,
                                separatorBuilder: (_, __) => Divider(
                                  height: 1,
                                  color: scheme.outlineVariant,
                                ),
                                itemBuilder: (context, index) {
                                  final suggestion = suggestions[index];
                                  return ListTile(
                                    dense: true,
                                    minLeadingWidth: 20,
                                    leading: Icon(
                                      Icons.menu_book_rounded,
                                      size: 18,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    title: Text(
                                      suggestion,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(color: scheme.onSurface),
                                    ),
                                    onTap: () {
                                      ref
                                          .read(searchQueryProvider.notifier)
                                          .state = suggestion;
                                      ref
                                          .read(
                                              searchSuggestionProvider.notifier)
                                          .state = [];
                                      onSubmit(context);
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      // -----------------------------

                      // --- Advanced Search Panel ---
                      _AdvancedSearchPanel(controller: _advancedController),

                      // Filters
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 520;
                          final itemWidth = wide
                              ? (constraints.maxWidth - 12) / 2
                              : constraints.maxWidth;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: itemWidth,
                                child: _FilterDropdown(
                                  label: l10n.filterType,
                                  value: dropdownTypeValue,
                                  values: typeValues.keys.toList(),
                                  onChanged: (val) {
                                    ref.read(selectedTypeState.notifier).state =
                                        val ?? 'All';
                                    MyLibraryDb.instance.savePreference(
                                        'filterType', val ?? 'All');
                                  },
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: _FilterDropdown(
                                  label: l10n.filterSortBy,
                                  value: dropdownSortValue,
                                  values: sortValues.keys.toList(),
                                  onChanged: (val) {
                                    ref.read(selectedSortState.notifier).state =
                                        val ?? 'Most Relevant';
                                    MyLibraryDb.instance.savePreference(
                                        'filterSort', val ?? 'Most Relevant');
                                  },
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: _FilterDropdown(
                                  label: l10n.filterFileType,
                                  value: dropDownFileTypeValue,
                                  values: fileType,
                                  onChanged: (val) {
                                    ref
                                        .read(selectedFileTypeState.notifier)
                                        .state = val ?? 'All';
                                    MyLibraryDb.instance.savePreference(
                                        'filterFileType', val ?? 'All');
                                  },
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: _FilterDropdown(
                                  label: l10n.languageSetting,
                                  value: dropdownLanguageValue,
                                  values: languageValues.keys.toList(),
                                  onChanged: (val) {
                                    ref
                                        .read(selectedLanguageState.notifier)
                                        .state = val ?? 'All';
                                    MyLibraryDb.instance.savePreference(
                                        'filterLanguage', val ?? 'All');
                                  },
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: _FilterDropdown(
                                  label: l10n.filterYearPublished,
                                  value: dropdownYearValue,
                                  values: yearValues,
                                  onChanged: (val) {
                                    ref.read(selectedYearState.notifier).state =
                                        val ?? 'All';
                                    MyLibraryDb.instance.savePreference(
                                        'filterYear', val ?? 'All');
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      if (hasActiveFilters)
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 4),
                          child: TextButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(Icons.filter_alt_off_rounded,
                                size: 18),
                            label: Text(l10n.clearFilters),
                          ),
                        ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> values;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: ValueKey('$label-$value'),
      isExpanded: true,
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      items: values
          .map<DropdownMenuItem<String>>((String item) => DropdownMenuItem(
                value: item,
                child: Text(
                  item,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}

// ====================================================================
// ADVANCED SEARCH PANEL
// Expandable metadata filters: author and publisher refine the plain
// text query into field-specific terms every provider understands.
// ====================================================================

class _AdvancedSearchPanel extends ConsumerStatefulWidget {
  const _AdvancedSearchPanel({required this.controller});

  final TextEditingController controller;

  @override
  ConsumerState<_AdvancedSearchPanel> createState() =>
      _AdvancedSearchPanelState();
}

class _AdvancedSearchPanelState extends ConsumerState<_AdvancedSearchPanel> {
  bool _expanded = false;
  late final TextEditingController _authorController;
  late final TextEditingController _publisherController;

  @override
  void initState() {
    super.initState();
    _authorController =
        TextEditingController(text: ref.read(searchAuthorProvider));
    _publisherController =
        TextEditingController(text: ref.read(searchPublisherProvider));
    ref.listenManual(searchAuthorProvider, (previous, next) {
      // Local edits already sit in the controller (possibly with trailing
      // spaces or casing the trimmed provider value drops). Only rewrite
      // the field when the provider was changed elsewhere, like Clear
      // filters.
      if (_authorController.text.trim() != next) {
        _authorController.text = next;
      }
    });
    ref.listenManual(searchPublisherProvider, (previous, next) {
      if (_publisherController.text.trim() != next) {
        _publisherController.text = next;
      }
    });
  }

  @override
  void dispose() {
    _authorController.dispose();
    _publisherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final hasActiveFields = ref.watch(searchAuthorProvider).isNotEmpty ||
        ref.watch(searchPublisherProvider).isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                ),
                label: Text(l10n.advancedSearch),
              ),
              if (hasActiveFields)
                Icon(
                  Icons.filter_alt_rounded,
                  size: 16,
                  color: scheme.secondary,
                ),
            ],
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              child: Column(
                children: [
                  TextField(
                    controller: _authorController,
                    decoration: InputDecoration(labelText: l10n.author),
                    onChanged: (value) => ref
                        .read(searchAuthorProvider.notifier)
                        .state = value.trim(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _publisherController,
                    decoration: InputDecoration(labelText: l10n.publisher),
                    onChanged: (value) => ref
                        .read(searchPublisherProvider.notifier)
                        .state = value.trim(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
