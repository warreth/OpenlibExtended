// Flutter imports:
import 'package:flutter/material.dart';
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/core/book_description.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:openlib/core/sources.dart';
import 'package:openlib/state/state.dart' show annaArchiveBaseUrlProvider;
import 'package:openlib/ui/components/ui_kit.dart';

/// The URL the "open in site" button opens for a book.
///
/// A real md5 (32 hex) means Anna's Archive carries the book under that
/// id, so the button opens the AA page. Z-Library results carry a short
/// book id, not an md5, and have no Anna's Archive page - pointing at AA
/// for them lands on the error the user sees as "link expired". Those
/// open their own source page instead. Null (a disabled button) only when
/// neither target is available.
@visibleForTesting
String? openInSiteUrl({
  required String link,
  required String md5,
  String? annaArchiveBaseUrl,
}) {
  final hasMd5 = RegExp(r'^[0-9a-f]{32}$', caseSensitive: false).hasMatch(md5);
  if (annasArchiveEnabled &&
      hasMd5 &&
      annaArchiveBaseUrl != null &&
      annaArchiveBaseUrl.isNotEmpty) {
    return '$annaArchiveBaseUrl/md5/$md5';
  }
  return link.isEmpty ? null : link;
}

class BookInfoWidget extends ConsumerWidget {
  final Widget child;
  final dynamic data;

  const BookInfoWidget({super.key, required this.child, required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The Anna's Archive base URL comes from the catalogue provider, so
    // build() starts no I/O of its own (that used to leave pending timers
    // in widget tests) and a test can stub the resolved mirror. It is only
    // used for books that really have an md5; Z-Library books open on
    // their own page instead (see [openInSiteUrl]).
    final aaBaseUrl = ref.watch(annaArchiveBaseUrlProvider).valueOrNull;
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final siteUrl = openInSiteUrl(
      link: (data.link ?? '').toString(),
      md5: (data.md5 ?? '').toString(),
      annaArchiveBaseUrl: aaBaseUrl,
    );
    final description =
        normalizedBookDescription(data.description as String?) ??
            l10n.noDescriptionAvailable;
    final thumbnail = ((data.thumbnail as String?) ?? '').trim();
    // SelectionArea makes title, author, info and description copyable.
    // The container must not be selectable itself, or taps on buttons in
    // the child slot stop working.
    return SafeArea(
      top: false,
      child: SelectionArea(
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.only(
                    left: 16, right: 16, top: 8, bottom: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Center(
                      child: BookCover(
                        imageUrl: thumbnail.isEmpty ? null : thumbnail,
                        width: 170,
                        height: 230,
                        borderRadius: 10,
                        // libgen.li serves /covers/ only with an ads.php
                        // Referer; the book page itself is a valid one.
                        httpHeaders: thumbnail.contains('libgen')
                            ? {'Referer': data.link}
                            : null,
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Title row with the open-in-site button inline.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            data.title,
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                              height: 1.25,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: Text(l10n.openInSite,
                              style: const TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            minimumSize: const Size(44, 40),
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: siteUrl == null
                              ? null
                              : () async {
                                  if (await canLaunchUrl(Uri.parse(siteUrl))) {
                                    await launchUrl(Uri.parse(siteUrl),
                                        mode: LaunchMode.externalApplication);
                                  } else if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(l10n.openLinkFailed)),
                                    );
                                  }
                                },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.person_outline_rounded,
                            size: 16, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            (data.author ?? l10n.unknown).toString(),
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.apartment_rounded,
                            size: 16, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            (data.publisher ?? l10n.unknown).toString(),
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if ((data.info ?? '').toString().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      AppTag(
                        label: (data.info ?? '').toString(),
                        background: scheme.surfaceContainerHighest,
                        foreground: scheme.onSurfaceVariant,
                      ),
                    ],
                    // child slot of page
                    child,
                    const Divider(height: 28),
                    Text(
                      l10n.descriptionLabel,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
