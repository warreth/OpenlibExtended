# flutter\_inappwebview\_windows

Local compatibility shim for
[`flutter_inappwebview`](https://pub.dev/packages/flutter_inappwebview).

This fork keeps the package's Dart API so code compiles, but it registers
**no native Windows implementation**. The upstream Windows native plugin
was removed because it released a static WinRT compositor during DLL
detach and failed on exit (#122).

## Restriction

Windows callers must use
[`desktop_webview_window`](https://pub.dev/packages/desktop_webview_window)
for visible web views. Calling `flutter_inappwebview` APIs on Windows can
still reach the upstream method channel - for example
`InAppBrowser.openUrlRequest` sends `open` - and fails with
`MissingPluginException` because this fork has no native handler.

## Upstream

Upstream `flutter_inappwebview` is an endorsed federated plugin whose
Windows implementation can be used without adding it to `pubspec.yaml`.
That guidance does not apply to this fork: keeping the Dart API is for
compatibility, not runtime support.
