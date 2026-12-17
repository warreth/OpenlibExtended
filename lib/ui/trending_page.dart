// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/ui/components/book_grid.dart';
import 'package:openlib/ui/components/error_widget.dart';
import 'package:openlib/ui/components/ui_kit.dart';
import 'package:openlib/ui/results_page.dart';

import 'package:openlib/state/state.dart'
    show getTrendingBooks, enableFiltersState, coverSizeScaleProvider;

class TrendingPage extends ConsumerWidget {
  const TrendingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trendingBooks = ref.watch(getTrendingBooks);
    final coverSizeScale = ref.watch(coverSizeScaleProvider);
    return trendingBooks.when(
        skipLoadingOnRefresh: false,
        data: (data) {
          if (data.isEmpty) {
            final l10n = AppLocalizations.of(context);
            return CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppEmptyState(
                    icon: Icons.auto_stories_rounded,
                    title: l10n.noResultsFound,
                    message: l10n.emptyStateRetryHint,
                  ),
                ),
              ],
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final metrics = BookGridMetrics.forWidth(
                  availableWidth: constraints.maxWidth - 10,
                  coverSizeScale: coverSizeScale,
                );
                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.only(top: 6, bottom: 16),
                      sliver: SliverGrid(
                        gridDelegate: metrics.gridDelegate,
                        delegate: SliverChildBuilderDelegate(
                          (BuildContext context, int index) {
                            return BookGridItem(
                              title: data[index].title ?? '',
                              coverUrl: data[index].thumbnail ?? '',
                              metrics: metrics,
                              onTap: () {
                                ref.read(enableFiltersState.notifier).state =
                                    false;
                                Navigator.push(context, MaterialPageRoute(
                                    builder: (BuildContext context) {
                                  return ResultPage(
                                      searchQuery: data[index].title!);
                                }));
                              },
                            );
                          },
                          childCount: data.length,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
        error: (error, _) {
          return CustomErrorWidget(
            error: error,
            stackTrace: StackTrace.empty,
            onRefresh: () {
              // ignore: unused_result
              ref.refresh(getTrendingBooks);
            },
          );
        },
        loading: () {
          return const AppLoadingState();
        });
  }
}
