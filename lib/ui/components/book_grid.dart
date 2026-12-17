// Dart imports:
import 'dart:math' as math;

// Flutter imports:
import 'package:flutter/material.dart';

/// Sizes for the responsive cover grids (Trending and category listings).
///
/// Covers keep their 105:145 ratio at the chosen size scale, and the
/// column count follows the available width instead of being fixed at
/// three, so wide windows show more books and the size slider changes
/// both the covers and the rows.
@immutable
class BookGridMetrics {
  const BookGridMetrics({
    required this.crossAxisCount,
    required this.coverWidth,
    required this.coverHeight,
    required this.mainAxisExtent,
  });

  static const double baseCoverWidth = 105;
  static const double baseCoverHeight = 145;
  static const double crossAxisSpacing = 10;
  static const double mainAxisSpacing = 10;
  // Two title lines at the largest font scale (2.0x) plus the top gap.
  static const double textAreaHeight = 72;
  static const double minScale = 0.8;
  static const double maxScale = 1.8;

  final int crossAxisCount;
  final double coverWidth;
  final double coverHeight;
  final double mainAxisExtent;

  /// Derives the grid geometry for [availableWidth] (the grid's own
  /// width inside its padding) and [coverSizeScale] (0.8-1.8).
  factory BookGridMetrics.forWidth({
    required double availableWidth,
    required double coverSizeScale,
  }) {
    final width = availableWidth.isFinite && availableWidth > 0
        ? availableWidth
        : baseCoverWidth + crossAxisSpacing;
    final scale = coverSizeScale.clamp(minScale, maxScale).toDouble();
    final desiredCoverWidth = baseCoverWidth * scale;
    final count = math.max(
      1,
      ((width + crossAxisSpacing) / (desiredCoverWidth + crossAxisSpacing))
          .floor(),
    );
    final cellWidth = (width - crossAxisSpacing * (count - 1)) / count;
    // Never let a cover exceed its cell at fractional window widths.
    final coverWidth = math.min(desiredCoverWidth, cellWidth);
    final coverHeight = coverWidth * (baseCoverHeight / baseCoverWidth);
    return BookGridMetrics(
      crossAxisCount: count,
      coverWidth: coverWidth,
      coverHeight: coverHeight,
      mainAxisExtent: coverHeight + textAreaHeight,
    );
  }

  SliverGridDelegate get gridDelegate =>
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: mainAxisSpacing,
        crossAxisSpacing: crossAxisSpacing,
        mainAxisExtent: mainAxisExtent,
      );
}
