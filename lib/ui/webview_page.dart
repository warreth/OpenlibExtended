// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:openlib/l10n/app_localizations.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:desktop_webview_window/desktop_webview_window.dart'
    as desktop_webview;
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:openlib/services/platform_utils.dart';
import 'package:openlib/services/logger.dart';
import 'package:openlib/services/ddos_protection_handler.dart';

/// Decodes the mirrored list captured from the page's JavaScript.
///
/// The script returns `JSON.stringify(links)`. Linux hands back that
/// string as-is; Windows (WebView2) evaluates it one level further and
/// method-channel-encodes the resulting JS string, so the value arrives
/// as a JSON string containing the JSON array. Parsing instead of
/// stripping brackets/quotes also keeps commas inside URL query strings
/// intact.
@visibleForTesting
List<String> decodeCapturedLinks(String raw, {required bool windows}) {
  final text = raw.trim();
  if (text.isEmpty || text == 'null') return const [];
  dynamic decoded;
  try {
    decoded = jsonDecode(text);
  } catch (_) {
    return const [];
  }
  if (windows && decoded is String) {
    try {
      decoded = jsonDecode(decoded);
    } catch (_) {
      return const [];
    }
  }
  if (decoded is! List) return const [];
  return [
    for (final item in decoded)
      if (item is String && item.startsWith('http')) item,
  ];
}

class Webview extends ConsumerStatefulWidget {
  const Webview({
    super.key,
    required this.url,
    this.showOverlay = true,
  });

  final String url;
  // When false, shows the full page for manual verification with CAPTCHA
  final bool showOverlay;

  @override
  // ignore: library_private_types_in_public_api
  _WebviewState createState() => _WebviewState();
}

class _WebviewState extends ConsumerState<Webview> {
  final GlobalKey webViewKey = GlobalKey();
  final AppLogger _logger = AppLogger();

  InAppWebViewController? webViewController;
  bool _isDesktopWebviewOpen = false;
  bool _linksFound = false;
  final List<String> _capturedDownloadLinks = [];
  Timer? _pollingTimer;
  Timer? _overlayTimeout;
  desktop_webview.Webview? _desktopWebview;

  /// How long the blocking overlay waits for a page that carries a
  /// download link before it gives up. Without it a page that never
  /// finishes loading (or a direct file link the WebView cannot render)
  /// left "Preparing download..." on screen forever (issue #117).
  static const Duration _overlayTimeoutDuration = Duration(seconds: 60);

  @override
  void initState() {
    super.initState();
    // On Linux and Windows, use desktop_webview_window
    // On Windows, this avoids "Graphics Context is not valid" (InAppWebView) issues in some environments (Wine/VMs)
    if (PlatformUtils.isLinux || PlatformUtils.isWindows) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openDesktopWebview();
      });
    } else if (widget.showOverlay) {
      // The overlay hides the page, so the user cannot act on whatever
      // the WebView is showing. Never leave it up indefinitely.
      _overlayTimeout = Timer(_overlayTimeoutDuration, _giveUpOnLinks);
    }
  }

  void _giveUpOnLinks() {
    if (_linksFound || !mounted) return;
    _linksFound = true;
    _logger.warning('No download links found before the timeout',
        tag: 'WebView', metadata: {'url': widget.url});
    unawaited(_closeDesktopWebview());
    Navigator.pop(context, const <String>[]);
  }

  Future<void> _openDesktopWebview() async {
    try {
      _logger.info("Opening desktop webview for Desktop",
          tag: "WebView", metadata: {"url": widget.url});

      // Get app documents directory for webview data
      final appDir = await getApplicationSupportDirectory();
      final webviewDataDir = io.Directory("${appDir.path}/webview_data");
      if (!await webviewDataDir.exists()) {
        await webviewDataDir.create(recursive: true);
      }

      final webview = await desktop_webview.WebviewWindow.create(
        configuration: desktop_webview.CreateConfiguration(
          windowHeight: 720,
          windowWidth: 1280,
          title: "Verify Access - OpenLibExtended",
          userDataFolderWindows: webviewDataDir.path,
        ),
      );
      // The page can be popped while the window is still being created;
      // don't adopt (or leak) a window the user no longer has a page for.
      if (!mounted || _linksFound) {
        if (PlatformUtils.isWindows) {
          try {
            webview.close();
          } catch (_) {}
        }
        return;
      }
      _desktopWebview = webview;

      setState(() {
        _isDesktopWebviewOpen = true;
      });

      // Handle webview close
      _desktopWebview!.onClose.then((_) {
        _pollingTimer?.cancel();
        _pollingTimer = null;
        _desktopWebview = null;
        _logger.info("Desktop webview closed by user",
            tag: "WebView",
            metadata: {"links_captured": _capturedDownloadLinks.length});
        if (mounted && !_linksFound) {
          _linksFound = true;
          Future.microtask(() {
            if (mounted) {
              Navigator.pop(context, _capturedDownloadLinks);
            }
          });
        }
      });

      // Launch the URL
      _desktopWebview!.launch(widget.url);

      // Start polling for download links after page loads
      await Future.delayed(const Duration(seconds: 2));
      _startPolling();
    } catch (e, stackTrace) {
      _logger.error("Failed to open desktop webview",
          tag: "WebView", error: e, stackTrace: stackTrace);
      if (mounted) {
        Navigator.pop(context, <String>[]);
      }
    }
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    // Poll every 3 seconds for download links or solved challenges
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      final webview = _desktopWebview;
      if (_linksFound || webview == null || !mounted) {
        timer.cancel();
        return;
      }

      try {
        if (!mounted || _desktopWebview == null) return;

        // Check current URL safely
        final currentUrl = await webview
            .evaluateJavaScript("window.location.href")
            .catchError((_) => null);
        if (currentUrl == null || _desktopWebview == null) return;

        final urlStr = currentUrl.toString().replaceAll('"', '');

        // Check page title to detect Cloudflare/Turnstile challenge
        final currentTitle = await webview
            .evaluateJavaScript("document.title")
            .catchError((_) => null);
        final titleStr = currentTitle?.toString().toLowerCase() ?? '';

        // Do not interrupt while user is actively solving a Cloudflare/Turnstile/DDoS challenge
        if (titleStr.contains("moment") ||
            titleStr.contains("cloudflare") ||
            titleStr.contains("attention required") ||
            titleStr.contains("ddos") ||
            urlStr.contains("cloudflare") ||
            urlStr.contains("challenge") ||
            urlStr.contains("turnstile") ||
            urlStr.contains("cf-browser")) {
          return;
        }

        // Try extracting document.cookie when challenge is completed
        try {
          final cookieStr = await webview
              .evaluateJavaScript("document.cookie")
              .catchError((_) => null);
          if (cookieStr != null &&
              cookieStr.toString() != "null" &&
              cookieStr.toString().isNotEmpty) {
            final rawCookies = cookieStr.toString().replaceAll('"', '');
            final domain = Uri.parse(widget.url).host;
            if (rawCookies.isNotEmpty && domain.isNotEmpty) {
              final parsedCookies = <io.Cookie>[];
              for (final pair in rawCookies.split(';')) {
                final parts = pair.trim().split('=');
                if (parts.length >= 2) {
                  parsedCookies.add(io.Cookie(
                      parts[0].trim(), parts.sublist(1).join('=').trim()));
                }
              }
              if (parsedCookies.isNotEmpty) {
                await DDoSProtectionHandler()
                    .storeCookies(domain, parsedCookies);
              }
            }
          }
        } catch (_) {}

        if (urlStr.contains("slow_download")) {
          // Extract slow_download link
          final result = await webview.evaluateJavaScript("""(function() {
              var paragraphTag = document.querySelector('p[class="mb-4 text-xl font-bold"]');
              if (paragraphTag) {
                var anchor = paragraphTag.querySelector('a');
                if (anchor && anchor.href) return anchor.href;
              }
              return null;
            })()""").catchError((_) => null);

          if (result != null &&
              result.toString() != "null" &&
              result.toString().isNotEmpty) {
            final link = result.toString().replaceAll('"', '');
            if (link.startsWith("http") &&
                !_capturedDownloadLinks.contains(link)) {
              _capturedDownloadLinks.add(link);
              _logger.info("Extracted slow_download link",
                  tag: "WebView", metadata: {"link": link});
              _returnLinksAndClose();
            }
          }
        } else {
          // Extract IPFS links
          final result = await webview.evaluateJavaScript("""(function() {
              var linkTags = document.querySelectorAll('ul>li>a');
              var links = [];
              linkTags.forEach(function(e) { 
                if (e.href && e.href.startsWith('http')) {
                  links.push(e.href); 
                }
              });
              return JSON.stringify(links);
            })()""").catchError((_) => null);

          if (result != null && result.toString() != "null") {
            final links = decodeCapturedLinks(
              result.toString(),
              windows: PlatformUtils.isWindows,
            );
            for (final link in links) {
              if (!_capturedDownloadLinks.contains(link)) {
                _capturedDownloadLinks.add(link);
              }
            }
            if (_capturedDownloadLinks.isNotEmpty) {
              _logger.info("Extracted mirror links",
                  tag: "WebView",
                  metadata: {"count": _capturedDownloadLinks.length});
              _returnLinksAndClose();
            }
          }
        }
      } catch (e) {
        // Ignore errors during polling, webview might be closed
      }
    });
  }

  /// Linux keeps its window (programmatic close crashed GTK); Windows closes.
  Future<void> _closeDesktopWebview() async {
    final webview = _desktopWebview;
    _desktopWebview = null;
    if (webview == null || !PlatformUtils.isWindows) return;
    try {
      webview.close();
    } catch (e) {
      _logger.debug("Could not close the desktop webview",
          tag: "WebView", metadata: {"error": e.toString()});
    }
  }

  void _returnLinksAndClose() async {
    if (_capturedDownloadLinks.isNotEmpty && !_linksFound && mounted) {
      _linksFound = true;
      _pollingTimer?.cancel();
      _overlayTimeout?.cancel();
      _logger.info("Returning download links",
          tag: "WebView", metadata: {"count": _capturedDownloadLinks.length});

      // Save links before any operations
      final links = List<String>.from(_capturedDownloadLinks);

      await _closeDesktopWebview();

      // Return the links immediately
      if (mounted) {
        Navigator.pop(context, links);
      }
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _overlayTimeout?.cancel();
    // Windows must not keep the WebView2 window behind the page.
    unawaited(_closeDesktopWebview());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Desktop (Linux/Windows): Show waiting message for desktop webview
    if (PlatformUtils.isLinux || PlatformUtils.isWindows) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: true,
          title: Text(AppLocalizations.of(context).verifyingAccess),
          actions: [
            TextButton.icon(
              onPressed: () {
                _pollingTimer?.cancel();
                _pollingTimer = null;
                _linksFound = true;
                unawaited(_closeDesktopWebview());
                if (mounted) {
                  Navigator.pop(context, _capturedDownloadLinks);
                }
              },
              icon: const Icon(Icons.check_circle),
              label: Text(AppLocalizations.of(context).done),
            ),
          ],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.open_in_browser,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                _isDesktopWebviewOpen
                    ? "Browser window is open"
                    : "Opening browser window...",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.symmetric(horizontal: 32),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.info_outline, size: 20),
                    const SizedBox(height: 8),
                    Text(
                      "1. Solve the CAPTCHA in the browser window\n"
                      "2. Wait for the page to fully load\n"
                      "3. Click 'Done' button above to continue",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Mobile (Android/iOS): Use InAppWebView
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: Text(AppLocalizations.of(context).verifyingAccess),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            InAppWebView(
              key: webViewKey,
              initialUrlRequest: URLRequest(url: WebUri(widget.url)),
              onWebViewCreated: (controller) {
                webViewController = controller;
              },
              onLoadStart: (controller, url) {},
              // A direct file link (see isDirectFileUrl) never reaches
              // onLoadStop: Android hands the attachment to the download
              // listener instead. Treat it as the link we came for.
              onDownloadStartRequest: (controller, request) {
                final url = request.url.toString();
                if (!url.startsWith('http')) return;
                _logger.info('WebView started a file download',
                    tag: 'WebView',
                    metadata: {
                      'url': url,
                      'mimeType': request.mimeType,
                      'contentDisposition': request.contentDisposition,
                    });
                if (!_capturedDownloadLinks.contains(url)) {
                  _capturedDownloadLinks.add(url);
                }
                _returnLinksAndClose();
              },
              onLoadStop: (controller, url) async {
                // Extract and store cookies after page load
                try {
                  final cookieManager = CookieManager.instance();
                  final cookies =
                      await cookieManager.getCookies(url: WebUri.uri(url!));
                  if (cookies.isNotEmpty) {
                    final ddosCookies = cookies
                        .map((c) => io.Cookie(c.name, c.value.toString()))
                        .toList();
                    final domain = url.host;
                    await DDoSProtectionHandler()
                        .storeCookies(domain, ddosCookies);
                    _logger.info('Cookies saved from WebView',
                        tag: 'WebView',
                        metadata: {
                          'domain': domain,
                          'count': ddosCookies.length
                        });
                  }
                } catch (e) {
                  _logger.debug('Failed to extract cookies from WebView',
                      tag: 'WebView', metadata: {'error': e.toString()});
                }

                // The overlay timeout or a download-start callback may
                // have returned while the cookies were being read.
                if (!mounted || _linksFound) return;

                List<String> bookDownloadLinks = [];
                if (url.toString().contains("slow_download")) {
                  String query =
                      """var paragraphTag=document.querySelector('p[class="mb-4 text-xl font-bold"]');var anchorTagHref=paragraphTag.querySelector('a').href;var url=()=>{return anchorTagHref};url();""";
                  String? mirrorLink = await webViewController
                      ?.evaluateJavascript(source: query);
                  if (mirrorLink != null) {
                    bookDownloadLinks.add(mirrorLink);
                  }
                } else {
                  String query =
                      """var ipfsLinkTags=document.querySelectorAll('ul>li>a');var ipfsLinks=[];var getIpfsLinks=()=>{ipfsLinkTags.forEach(e=>{ipfsLinks.push(e.href)});return ipfsLinks};getIpfsLinks();""";
                  List<dynamic> mirrorLinks = await webViewController
                      ?.evaluateJavascript(source: query);
                  bookDownloadLinks = mirrorLinks.cast<String>();
                }

                if (bookDownloadLinks.isNotEmpty) {
                  for (final link in bookDownloadLinks) {
                    if (link.startsWith('http') &&
                        !_capturedDownloadLinks.contains(link)) {
                      _capturedDownloadLinks.add(link);
                    }
                  }
                  // Keep the short settle delay, but let
                  // _returnLinksAndClose decide: the overlay timeout or a
                  // download-start callback may already have returned, and
                  // a second pop would close the book page underneath.
                  Future.delayed(
                      const Duration(milliseconds: 70), _returnLinksAndClose);
                }
              },
            ),
            // Loading overlay to hide countdown - only shown when showOverlay is true
            if (widget.showOverlay)
              Positioned.fill(
                child: Container(
                  color: Theme.of(context)
                      .colorScheme
                      .surface
                      .withValues(alpha: 0.9),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: CircularProgressIndicator(
                            color: Theme.of(context).colorScheme.secondary,
                            strokeWidth: 3,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Preparing download...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            'Please wait while we verify access and fetch download links',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .colorScheme
                                  .tertiary
                                  .withValues(alpha: 0.67),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
