// User-friendly error display widget with solutions
// Handles network errors, Cloudflare blocks, connectivity issues

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:openlib/l10n/app_localizations.dart';

// Package imports:
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:openlib/services/network_error.dart';
import 'package:openlib/services/logger.dart';
import 'package:openlib/services/platform_utils.dart';
import 'package:openlib/ui/challenge_solver_page.dart';
import 'package:openlib/ui/components/ui_kit.dart';
import 'package:openlib/ui/themes.dart';

class CustomErrorWidget extends StatelessWidget {
  final Object error;
  final StackTrace stackTrace;
  final VoidCallback? onRefresh;

  CustomErrorWidget({
    super.key,
    required this.error,
    required this.stackTrace,
    this.onRefresh,
  }) {
    // Log the error for debugging
    final logger = AppLogger();
    logger.error(
      "Error displayed to user",
      tag: "ErrorWidget",
      error: error,
      stackTrace: stackTrace,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Convert error to NetworkError for unified handling
    final networkError = _parseError(error);

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildErrorIcon(context, networkError.type),
                const SizedBox(height: 20),
                _buildErrorTitle(context, networkError),
                const SizedBox(height: 18),
                _buildSolutionCard(context, networkError),
                const SizedBox(height: 20),
                if (onRefresh != null) _buildRefreshButton(context),
                const SizedBox(height: 10),
                if (networkError.rawResponseBody != null)
                  _buildShowDetailsButton(context, networkError),
                if (networkError.type == NetworkErrorType.cloudflareBlock)
                  _buildOpenBrowserButton(context),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Parse any error into a NetworkError
  NetworkError _parseError(Object error) {
    if (error is NetworkError) {
      return error;
    }

    // Check for legacy socket exception marker
    if (error.toString().contains("socketException")) {
      return NetworkError(
        type: NetworkErrorType.noInternet,
        userMessage: "Unable to access the internet",
        solution:
            "Check your internet connection. Make sure WiFi or mobile data is enabled.",
      );
    }

    // Convert to NetworkError
    return NetworkError.fromException(error);
  }

  IconData _iconForType(NetworkErrorType type) {
    switch (type) {
      case NetworkErrorType.noInternet:
        return Icons.wifi_off_rounded;
      case NetworkErrorType.cloudflareBlock:
        return Icons.shield_rounded;
      case NetworkErrorType.forbidden:
        return Icons.block_rounded;
      case NetworkErrorType.timeout:
        return Icons.timer_off_rounded;
      case NetworkErrorType.serverUnavailable:
        return Icons.cloud_off_rounded;
      case NetworkErrorType.rateLimited:
        return Icons.speed_rounded;
      case NetworkErrorType.dnsError:
        return Icons.dns_rounded;
      case NetworkErrorType.sslError:
        return Icons.lock_open_rounded;
      default:
        return Icons.error_outline_rounded;
    }
  }

  Color _accentForType(BuildContext context, NetworkErrorType type) {
    switch (type) {
      case NetworkErrorType.cloudflareBlock:
      case NetworkErrorType.forbidden:
      case NetworkErrorType.rateLimited:
      case NetworkErrorType.dnsError:
        return context.warningColor;
      case NetworkErrorType.serverUnavailable:
        return context.colors.onSurfaceVariant;
      case NetworkErrorType.noInternet:
      case NetworkErrorType.timeout:
      case NetworkErrorType.sslError:
      default:
        return context.colors.error;
    }
  }

  // Build appropriate icon based on error type
  Widget _buildErrorIcon(BuildContext context, NetworkErrorType type) {
    final accent = _accentForType(context, type);
    return Center(
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.10),
          shape: BoxShape.circle,
          border: Border.all(color: accent.withValues(alpha: 0.22)),
        ),
        child: Icon(_iconForType(type), size: 40, color: accent),
      ),
    );
  }

  // Build error title
  Widget _buildErrorTitle(BuildContext context, NetworkError networkError) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          networkError.userMessage,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
                height: 1.25,
              ),
        ),
      ],
    );
  }

  // Build solution card with actionable advice
  Widget _buildSolutionCard(BuildContext context, NetworkError networkError) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final accent = _accentForType(context, networkError.type);

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: accent,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.whatToDo,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            networkError.solution,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.5,
                  color: scheme.onSurface,
                ),
          ),
          // Challenge solving failed invisibly on this device: point at
          // the background-verification toggle in settings.
          if (networkError.type == NetworkErrorType.cloudflareBlock) ...[
            const SizedBox(height: 12),
            Text(
              l10n.backgroundVerificationFix,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.4,
                    color: context.warningColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
          // Show VPN recommendation prominently for blocked content
          if (networkError.type == NetworkErrorType.cloudflareBlock ||
              networkError.type == NetworkErrorType.dnsError ||
              networkError.type == NetworkErrorType.forbidden) ...[
            const SizedBox(height: 16),
            _buildVpnRecommendation(context),
          ],
        ],
      ),
    );
  }

  // Build VPN recommendation banner
  Widget _buildVpnRecommendation(BuildContext context) {
    final info = context.infoColor;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: info.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: info.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Icon(Icons.vpn_key_rounded, color: info, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).tryUsingVpn,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: info,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  AppLocalizations.of(context).vpnHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        height: 1.35,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Build refresh button
  Widget _buildRefreshButton(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        onPressed: onRefresh,
        icon: const Icon(Icons.refresh_rounded),
        label: Text(AppLocalizations.of(context).tryAgain),
      ),
    );
  }

  // Build show details button for advanced users
  Widget _buildShowDetailsButton(
      BuildContext context, NetworkError networkError) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: TextButton.icon(
        onPressed: () => _showDetailsDialog(context, networkError),
        icon: const Icon(Icons.info_outline_rounded, size: 18),
        label: Text(AppLocalizations.of(context).showBlockedContent),
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurfaceVariant,
        ),
      ),
    );
  }

  // Build open in browser button for DDoS/Captcha challenges
  Widget _buildOpenBrowserButton(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        onPressed: () => _openInBrowser(context),
        icon: const Icon(Icons.open_in_browser_rounded),
        label: Text(AppLocalizations.of(context).verifyInBrowser),
      ),
    );
  }

  // Open browser to allow user to manually solve captcha/verification
  void _openInBrowser(BuildContext context) {
    final networkError = _parseError(error);
    final targetUrl = networkError.blockedUrl;

    // Show dialog with embedded and system browser options
    showDialog(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final scheme = Theme.of(context).colorScheme;
        final info = context.infoColor;
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.security_rounded, color: context.warningColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(l10n.manualVerificationRequired),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.manualVerificationDialogBody,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: info.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: info.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_rounded, color: info),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.manualVerificationDialogNote,
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            if (targetUrl != null)
              OutlinedButton.icon(
                onPressed: () async {
                  Navigator.pop(context);
                  final uri = Uri.parse(targetUrl);
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                icon: const Icon(Icons.language, size: 18),
                label: Text(l10n.systemBrowser),
              ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                // Trigger webview for verification
                _triggerBrowserVerification(context);
              },
              icon: const Icon(Icons.open_in_browser_rounded, size: 18),
              label: Text(l10n.embeddedBrowser),
            ),
          ],
        );
      },
    );
  }

  // Trigger browser verification. On mobile the in-app solver page loads the
  // blocked URL, waits for the challenge to clear and captures the rendered
  // HTML. On desktop the in-app webview plugin is unavailable, so the system
  // browser is the only manual fallback.
  void _triggerBrowserVerification(BuildContext context) {
    final networkError = _parseError(error);
    final targetUrl = networkError.blockedUrl;

    if (targetUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).unableToOpenVerification),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    if (PlatformUtils.isMobile) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChallengeSolverPage(url: targetUrl),
        ),
      ).then((solved) {
        if (solved == true && onRefresh != null && context.mounted) {
          onRefresh!();
        }
      });
    } else {
      launchUrl(Uri.parse(targetUrl), mode: LaunchMode.externalApplication);
    }
  }

  // Show dialog with raw response for debugging
  void _showDetailsDialog(BuildContext context, NetworkError networkError) {
    showDialog(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.code_rounded, size: 22),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.blockedPageContent)),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (networkError.technicalDetails != null) ...[
                    Text(
                      "Error: ${networkError.technicalDetails}",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      _formatResponseBody(
                        networkError.rawResponseBody ?? l10n.noContentAvailable,
                        l10n,
                      ),
                      style: TextStyle(
                        fontFamily: "monospace",
                        fontSize: 11,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(
                  text: networkError.rawResponseBody ?? "",
                ));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.copiedToClipboard)),
                );
              },
              child: Text(l10n.copy),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }

  // Format response body for display
  String _formatResponseBody(String body, AppLocalizations l10n) {
    // Limit length for display
    if (body.length > 3000) {
      return "${body.substring(0, 3000)}\n\n${l10n.responseTruncated(body.length)}";
    }
    return body;
  }
}

// Simple error snackbar for quick inline errors
class ErrorSnackbar {
  static void show(BuildContext context, Object error,
      {VoidCallback? onRetry}) {
    final networkError =
        error is NetworkError ? error : NetworkError.fromException(error);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              networkError.userMessage,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              networkError.solution.split("\n").first,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        action: onRetry != null
            ? SnackBarAction(
                label: AppLocalizations.of(context).retry,
                onPressed: onRetry,
              )
            : null,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
