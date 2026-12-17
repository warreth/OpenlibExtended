// Anna's Archive shut down: the onboarding donation step must show the
// shutdown notice naming the libraries that still work instead of a
// donation-key field, and the rest of onboarding must keep working.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/ui/onboarding/onboarding_page.dart';

class _FakePathProvider extends PathProviderPlatform {
  static const base = '/tmp/openlib_onboarding_test';

  @override
  Future<String?> getApplicationSupportPath() async => base;

  @override
  Future<String?> getApplicationDocumentsPath() async => base;

  @override
  Future<String?> getTemporaryPath() async => base;

  @override
  Future<String?> getLibraryPath() async => base;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    PathProviderPlatform.instance = _FakePathProvider();
  });

  testWidgets(
      "onboarding shows Anna's Archive shutdown notice instead of donation",
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OnboardingPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final l10n =
        AppLocalizations.of(tester.element(find.byType(OnboardingPage)));

    Future<void> next() async {
      await tester.tap(find.text(l10n.next));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    // Welcome -> Storage -> Updates -> Donation (replaced by notice).
    await next();
    await tester.pump(const Duration(milliseconds: 100));
    await next();
    await next();

    expect(find.text(l10n.annaShutdownTitle), findsOneWidget);
    expect(find.text(l10n.annaShutdownBody), findsOneWidget);
    expect(find.byIcon(Icons.heart_broken), findsOneWidget);
    expect(find.text(l10n.supportAnnasArchive), findsNothing);
    expect(find.text(l10n.donationPitch), findsNothing);
    expect(find.byType(TextField), findsNothing,
        reason: 'no donation-key field while Anna\'s Archive is disabled');

    // The next step still advances to the sponsor page.
    await next();
    expect(find.text(l10n.supportThisApp), findsOneWidget);
    expect(find.text(l10n.annaShutdownTitle), findsNothing);
  });

  testWidgets('theme step fits a 300px wide window without overflowing',
      (tester) async {
    tester.view.physicalSize = const Size(300, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OnboardingPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final l10n =
        AppLocalizations.of(tester.element(find.byType(OnboardingPage)));

    Future<void> next() async {
      await tester.tap(find.text(l10n.next));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    for (var i = 0; i < 5; i++) {
      await next();
    }

    expect(find.text(l10n.chooseTheme), findsOneWidget);
    expect(find.text(l10n.lightThemeShort), findsOneWidget);
    expect(find.text(l10n.darkThemeShort), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
