import 'package:openlib/core/book_language.dart';
import 'package:openlib/l10n/app_localizations.dart';
// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:openlib/state/state.dart'
    show checkIdExists, resultCoverProvider;
import 'package:openlib/ui/components/ui_kit.dart';

// Extract file type from book info string
String? getFileType(String? info) {
  if (info == null || info.isEmpty) return null;
  final infoLower = info.toLowerCase();
  if (infoLower.contains('pdf')) return "PDF";
  if (infoLower.contains('epub')) return "Epub";
  if (infoLower.contains('cbr')) return "Cbr";
  if (infoLower.contains('cbz')) return "Cbz";
  return null;
}

String? getLanguage(String? info) => bookLanguageName(info);

/// Same-host Referer for libgen cover URLs, null for everything else.
/// libgen mirrors serve /covers/ only with an ads.php Referer from the
/// same host; the host is read from the cover URL itself so the app
/// hardcodes no mirror address.
Map<String, String>? _coverHeaders(String? coverUrl) {
  if (coverUrl == null || !coverUrl.contains('libgen')) return null;
  final origin = Uri.tryParse(coverUrl)?.origin;
  if (origin == null) return null;
  return {'Referer': '$origin/ads.php?md5=cover-lookup'};
}

class BookInfoCard extends ConsumerWidget {
  const BookInfoCard({
    super.key,
    required this.title,
    required this.author,
    required this.publisher,
    required this.thumbnail,
    required this.info,
    required this.link,
    required this.onClick,
    this.onLongPress,
    this.md5,
    this.source,
  });

  final String title;
  final String author;
  final String publisher;
  final String? thumbnail;
  final String? info;
  final String link;
  final VoidCallback onClick;
  final VoidCallback? onLongPress;
  final String? md5;

  /// Catalog name this result came from; shown as a small chip.
  final String? source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final String? fileType = getFileType(info);
    final String? language = getLanguage(info);

    // Check if book is downloaded (only if md5 is provided)
    final isDownloaded = md5 != null
        ? ref.watch(checkIdExists(md5!))
        : const AsyncValue<bool>.data(false);

    // LibGen search rows ship without covers; resolve one lazily from
    // the book's ads.php page (it carries the cover URL).
    final hasThumbnail = thumbnail != null && thumbnail!.isNotEmpty;
    final lazyCover =
        hasThumbnail ? null : ref.watch(resultCoverProvider(link)).valueOrNull;
    final coverUrl = hasThumbnail ? thumbnail : lazyCover;

    final fallback = Container(
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.auto_stories_rounded,
        color: scheme.onSurfaceVariant,
        size: 30,
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onClick,
          onLongPress: onLongPress,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Book thumbnail with download indicator
                SizedBox(
                  width: 92,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (coverUrl == null || coverUrl.isEmpty)
                        fallback
                      else
                        CachedNetworkImage(
                          imageUrl: coverUrl,
                          // libgen mirrors serve /covers/ only with a
                          // same-host ads.php Referer; without it the
                          // response is 200 but empty. The host comes
                          // from the cover URL itself, so no mirror
                          // address is baked into the app.
                          httpHeaders: _coverHeaders(coverUrl),
                          fit: BoxFit.cover,
                          placeholder: (context, url) => fallback,
                          errorWidget: (context, url, error) => fallback,
                        ),
                      if (isDownloaded.valueOrNull == true)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? scheme.inversePrimary
                                  : const Color(0xFF1D6B3E),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? scheme.onPrimary
                                  : Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                            height: 1.25,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 4),
                        if (publisher.isNotEmpty) ...[
                          Text(
                            '${l10n.publisher}: $publisher',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(
                          '${l10n.languageSetting}: ${language ?? l10n.unknown}',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (source != null && source!.isNotEmpty) ...[
                              Flexible(
                                flex: 0,
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 120),
                                  child: AppTag(label: source!),
                                ),
                              ),
                              const SizedBox(width: 5),
                            ],
                            if (fileType != null) ...[
                              AppTag(
                                label: fileType,
                                background: scheme.surfaceContainerHighest,
                                foreground: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 5),
                            ],
                            Expanded(
                              child: Text(
                                author,
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
