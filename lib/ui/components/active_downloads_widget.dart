// Flutter imports:
import 'package:flutter/material.dart';
import 'package:openlib/l10n/app_localizations.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:openlib/services/download_manager.dart';
import 'package:openlib/state/state.dart';
import 'package:openlib/ui/webview_page.dart';
import 'package:openlib/ui/themes.dart';

class ActiveDownloadsWidget extends ConsumerWidget {
  const ActiveDownloadsWidget({super.key});

  String _bytesToFileSize(int bytes) {
    const int decimals = 1;
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    if (bytes == 0) return '0${suffixes[0]}';
    var i = 0;
    var size = bytes.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(decimals)}${suffixes[i]}';
  }

  String _getStatusText(DownloadStatus status, AppLocalizations l10n) {
    switch (status) {
      case DownloadStatus.queued:
        return l10n.downloadQueued;
      case DownloadStatus.fetchingMirrors:
        return l10n.downloadFetchingMirrors;
      case DownloadStatus.downloadingMirrors:
        return l10n.downloadFindingMirror;
      case DownloadStatus.downloading:
        return l10n.downloadDownloading;
      case DownloadStatus.paused:
        return l10n.downloadPaused;
      case DownloadStatus.verifying:
        return l10n.downloadVerifying;
      case DownloadStatus.completed:
        return l10n.downloadCompleted;
      case DownloadStatus.failed:
        return l10n.downloadFailed;
      case DownloadStatus.cancelled:
        return l10n.downloadCancelled;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadsAsync = ref.watch(activeDownloadsProvider);

    return downloadsAsync.when(
      data: (downloads) {
        if (downloads.isEmpty) {
          return const SizedBox.shrink();
        }

        final scheme = Theme.of(context).colorScheme;
        final l10n = AppLocalizations.of(context);
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.download_rounded,
                      size: 18,
                      color: scheme.secondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.downloadsTitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: scheme.secondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${downloads.length}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: scheme.onSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: downloads.length > 2 ? 220 : null,
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  physics: downloads.length > 2
                      ? const AlwaysScrollableScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  itemCount: downloads.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: scheme.outlineVariant,
                  ),
                  itemBuilder: (context, index) {
                    final task = downloads.values.elementAt(index);
                    final item = _DownloadItem(
                      key: ValueKey(task.id),
                      task: task,
                      bytesToFileSize: _bytesToFileSize,
                      getStatusText: (status) => _getStatusText(status, l10n),
                    );
                    if (task.status != DownloadStatus.failed) return item;
                    return Dismissible(
                      key: ValueKey('failed-${task.id}'),
                      direction: DismissDirection.horizontal,
                      onDismissed: (_) => ref
                          .read(downloadManagerProvider)
                          .removeDownload(task.id),
                      child: item,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _DownloadItem extends ConsumerStatefulWidget {
  final DownloadTask task;
  final String Function(int) bytesToFileSize;
  final String Function(DownloadStatus) getStatusText;

  const _DownloadItem({
    super.key,
    required this.task,
    required this.bytesToFileSize,
    required this.getStatusText,
  });

  @override
  ConsumerState<_DownloadItem> createState() => _DownloadItemState();
}

class _DownloadItemState extends ConsumerState<_DownloadItem> {
  // Track if auto-verification has been triggered
  bool _autoVerificationTriggered = false;
  bool _isVerifying = false;

  /// Short source name for the mirror currently serving this download.
  String? get _activeMirrorLabel {
    final url = widget.task.mirrors.isNotEmpty
        ? widget.task.mirrors.first
        : widget.task.mirrorUrl;
    if (url == null || url.isEmpty) return null;
    return mirrorSourceLabel(url);
  }

  @override
  void initState() {
    super.initState();
    // Auto-trigger verification if manual verification is required
    _checkAndTriggerAutoVerification();
  }

  @override
  void didUpdateWidget(_DownloadItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Check again if task status changed
    if (oldWidget.task.status != widget.task.status) {
      _checkAndTriggerAutoVerification();
    }
  }

  // Automatically trigger verification when manual verification is required
  void _checkAndTriggerAutoVerification() {
    if (_autoVerificationTriggered || _isVerifying) return;

    final task = widget.task;
    if (task.status == DownloadStatus.failed &&
        task.errorMessage?.contains('Manual verification required') == true &&
        task.mirrorUrl != null) {
      _autoVerificationTriggered = true;
      // Use post-frame callback to ensure context is ready
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _triggerVerification();
        }
      });
    }
  }

  // Open webview for manual verification with visible countdown/CAPTCHA
  Future<void> _triggerVerification() async {
    final task = widget.task;
    if (task.mirrorUrl == null || _isVerifying) return;

    if (mounted) {
      setState(() {
        _isVerifying = true;
      });
    }

    final downloadManager = ref.read(downloadManagerProvider);

    final List<String>? mirrors = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) => Webview(
          url: task.mirrorUrl!,
          showOverlay: false, // Show full page for CAPTCHA interaction
        ),
      ),
    );

    if (mirrors != null && mirrors.isNotEmpty && mounted) {
      await downloadManager.restartDownloadWithMirrors(task.id, mirrors);
    }

    if (mounted) {
      setState(() {
        _isVerifying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final downloadManager = ref.read(downloadManagerProvider);
    final task = widget.task;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Status icon
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _getStatusColor(task.status, context)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: _buildStatusIcon(task.status, context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          widget.getStatusText(task.status),
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _getStatusColor(task.status, context),
                          ),
                        ),
                        if (_activeMirrorLabel != null) ...[
                          Text(
                            ' • ',
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              _activeMirrorLabel!,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (task.author != null && task.author!.isNotEmpty) ...[
                          Text(
                            ' • ',
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              task.author!,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (task.status == DownloadStatus.downloading ||
                  task.status == DownloadStatus.downloadingMirrors ||
                  task.status == DownloadStatus.fetchingMirrors ||
                  task.status == DownloadStatus.queued) ...[
                IconButton(
                  icon: Icon(
                    Icons.pause_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  onPressed: () {
                    downloadManager.pauseDownload(task.id);
                  },
                  tooltip: AppLocalizations.of(context).pauseDownload,
                ),
              ],
              if (task.status == DownloadStatus.paused) ...[
                IconButton(
                  icon: Icon(
                    Icons.play_arrow_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  onPressed: () {
                    downloadManager.resumeDownload(task.id);
                  },
                  tooltip: AppLocalizations.of(context).resumeDownload,
                ),
              ],
              if (task.status == DownloadStatus.failed)
                IconButton(
                  icon: Icon(Icons.close_rounded,
                      size: 20, color: scheme.onSurfaceVariant),
                  onPressed: () => downloadManager.removeDownload(task.id),
                  tooltip: AppLocalizations.of(context).close,
                ),
              if (task.status != DownloadStatus.completed &&
                  task.status != DownloadStatus.failed)
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  onPressed: () {
                    downloadManager.cancelDownload(task.id);
                  },
                  tooltip: AppLocalizations.of(context).cancelDownload,
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (task.status == DownloadStatus.downloading ||
              task.status == DownloadStatus.paused) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: task.progress,
                minHeight: 6,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.secondary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(task.progress * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: scheme.secondary,
                  ),
                ),
                Text(
                  '${widget.bytesToFileSize(task.downloadedBytes)} / ${widget.bytesToFileSize(task.totalBytes)}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color:
                        Theme.of(context).colorScheme.tertiary.withAlpha(140),
                  ),
                ),
              ],
            ),
          ] else if (task.status == DownloadStatus.downloadingMirrors ||
              task.status == DownloadStatus.fetchingMirrors ||
              task.status == DownloadStatus.queued ||
              task.status == DownloadStatus.verifying) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                minHeight: 6,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.secondary,
              ),
            ),
          ] else if (task.status == DownloadStatus.failed) ...[
            if (task.errorMessage?.contains('Manual verification required') ==
                true) ...[
              // Show "Verify" button for manual verification required error
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: context.warningColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: context.warningColor.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: context.warningColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        task.errorMessage ?? 'Manual verification required',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.warningColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _isVerifying ? null : _triggerVerification,
                      style: TextButton.styleFrom(
                        backgroundColor: context.warningColor,
                        foregroundColor: scheme.surface,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        minimumSize: const Size(44, 36),
                      ),
                      child: _isVerifying
                          ? const SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              AppLocalizations.of(context).verify,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Show regular error for other failures
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.errorContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: scheme.error.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 16,
                      color: scheme.error,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        task.errorMessage ??
                            AppLocalizations.of(context).downloadFailedDefault,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        downloadManager.retryDownload(task.id);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: scheme.secondary,
                        foregroundColor: scheme.onSecondary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        minimumSize: const Size(44, 36),
                      ),
                      child: Text(
                        AppLocalizations.of(context).retry,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildStatusIcon(DownloadStatus status, BuildContext context) {
    switch (status) {
      case DownloadStatus.queued:
        return Icon(
          Icons.schedule_rounded,
          size: 18,
          color: _getStatusColor(status, context),
        );
      case DownloadStatus.fetchingMirrors:
        return SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _getStatusColor(status, context),
          ),
        );
      case DownloadStatus.downloadingMirrors:
        return SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _getStatusColor(status, context),
          ),
        );
      case DownloadStatus.downloading:
        return Icon(
          Icons.arrow_downward_rounded,
          size: 18,
          color: _getStatusColor(status, context),
        );
      case DownloadStatus.paused:
        return Icon(
          Icons.pause_rounded,
          size: 18,
          color: _getStatusColor(status, context),
        );
      case DownloadStatus.verifying:
        return SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _getStatusColor(status, context),
          ),
        );
      case DownloadStatus.completed:
        return Icon(
          Icons.check_circle_rounded,
          size: 18,
          color: _getStatusColor(status, context),
        );
      case DownloadStatus.failed:
        return Icon(
          Icons.error_rounded,
          size: 18,
          color: _getStatusColor(status, context),
        );
      case DownloadStatus.cancelled:
        return Icon(
          Icons.cancel_rounded,
          size: 18,
          color: _getStatusColor(status, context),
        );
    }
  }

  Color _getStatusColor(DownloadStatus status, BuildContext context) {
    switch (status) {
      case DownloadStatus.queued:
      case DownloadStatus.paused:
        return context.warningColor;
      case DownloadStatus.fetchingMirrors:
      case DownloadStatus.downloadingMirrors:
      case DownloadStatus.downloading:
        return Theme.of(context).colorScheme.secondary;
      case DownloadStatus.verifying:
        return context.infoColor;
      case DownloadStatus.completed:
        return context.successColor;
      case DownloadStatus.failed:
        return Theme.of(context).colorScheme.error;
      case DownloadStatus.cancelled:
        return Theme.of(context).colorScheme.onSurfaceVariant;
    }
  }
}
