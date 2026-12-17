// Issue #122: Windows must not load native TTS or inappwebview, whose
// WinRT objects crash at startup/exit. Assert on the generated plugin
// files, because those decide what the build links and registers.

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter_test/flutter_test.dart';

// Package imports:
import 'package:yaml/yaml.dart';

void main() {
  final registrant =
      File('windows/flutter/generated_plugin_registrant.cc').readAsStringSync();
  final cmake =
      File('windows/flutter/generated_plugins.cmake').readAsStringSync();

  test('Windows never registers the crashing inappwebview plugin', () {
    expect(registrant, isNot(contains('FlutterInappwebviewWindowsPlugin')));
    expect(cmake, isNot(contains('flutter_inappwebview_windows')),
        reason: 'the Windows build must not compile the native plugin');
  });

  test('Windows never registers the flutter_tts native plugin', () {
    expect(registrant, isNot(contains('FlutterTtsPlugin')),
        reason: 'registering flutter_tts creates WinRT speech objects');
    expect(cmake, isNot(contains('flutter_tts')),
        reason: 'the Windows build must not compile flutter_tts');
  });

  test('the inappwebview fork keeps Dart registration but no native plugin',
      () {
    final pubspec = loadYaml(File(
            'third_party/flutter_inappwebview_windows/pubspec.yaml')
        .readAsStringSync()) as Map;
    final windows = ((pubspec['flutter'] as Map)['plugin'] as Map)['platforms']
        as Map;
    final platform = windows['windows'] as Map;

    expect(platform['dartPluginClass'], 'WindowsInAppWebViewPlatform',
        reason: 'the federated package still needs a Windows implementation');
    expect(platform, isNot(contains('pluginClass')),
        reason: 'no native plugin means no static WinRT compositor');
  });

  test('the vendored flutter_tts fork has no Windows platform', () {
    final pubspec = loadYaml(
        File('third_party/flutter_tts/pubspec.yaml').readAsStringSync()) as Map;
    final platforms =
        (pubspec['flutter'] as Map)['plugin']?['platforms'] as Map?;

    expect(platforms?.keys, isNot(contains('windows')));
    // The other platforms must stay, or the dependency override would
    // silently disable read-aloud on the phones that do use it.
    expect(platforms?.keys,
        containsAll(<String>['android', 'ios', 'macos', 'web']));
  });
}
