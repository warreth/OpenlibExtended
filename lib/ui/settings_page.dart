// Dart imports:
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:openlib/services/backup_service.dart';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/files.dart';
import 'package:openlib/services/platform_utils.dart';
import 'package:openlib/services/update_checker.dart';
import 'package:permission_handler/permission_handler.dart';

// Project imports:
import 'package:openlib/core/sources.dart';
import 'package:openlib/services/database.dart';
import 'package:openlib/services/logger.dart';
import 'package:openlib/services/search_manager.dart';
import 'package:openlib/services/webview_challenge_solver.dart';
import 'package:openlib/ui/components/snack_bar_widget.dart';
import 'package:openlib/ui/components/reader_app_setting.dart';
import 'package:openlib/ui/components/ui_kit.dart';
import 'package:openlib/ui/about_page.dart';
import 'package:openlib/ui/instances_page.dart';
import 'package:openlib/ui/onboarding/onboarding_page.dart';

import 'package:openlib/state/state.dart'
    show
        themeModeProvider,
        fontSizeScaleProvider,
        coverSizeScaleProvider,
        showManualDownloadButtonProvider,
        backgroundVerificationProvider,
        donationKeyProvider,
        myLibraryProvider,
        searchProviderToggles,
        localeOverrideProvider;

// Scans a directory for book files (epub, pdf) and imports them to the library database
Future<void> scanAndImportBooks(
    String directoryPath, MyLibraryDb database, WidgetRef ref) async {
  try {
    final directory = Directory(directoryPath);
    if (!await directory.exists()) return;

    final files = directory.listSync(recursive: false);
    int importedCount = 0;

    for (var entity in files) {
      if (entity is File) {
        final fileName = entity.path.split('/').last;
        final extension = fileName.split('.').last.toLowerCase();

        // Only process epub and pdf files
        if (extension == 'epub' || extension == 'pdf') {
          // Extract the md5 hash from the filename (the part before the extension)
          final parts = fileName.split('.');
          if (parts.length >= 2) {
            final md5 = parts.sublist(0, parts.length - 1).join('.');

            // Check if this book already exists in the database
            final exists = await database.checkIdExists(md5);
            if (!exists) {
              // Create a minimal book entry for the imported file
              final book = MyBook(
                id: md5,
                title:
                    md5, // Use filename as title since we don't have metadata
                author: "Unknown",
                thumbnail: "",
                link: "",
                publisher: "",
                info: "",
                description: "",
                format: extension,
              );
              await database.insert(book);
              importedCount++;
            }
          }
        }
      }
    }

    // Refresh the library provider to show new books
    if (importedCount > 0) {
      // ignore: unused_result
      ref.refresh(myLibraryProvider);
    }
  } catch (e) {
    // Silently fail - don't interrupt user flow
  }
}

Future<void> requestStoragePermission() async {
  // Desktop platforms don't require runtime storage permissions
  if (PlatformUtils.isDesktop) return;

  // Check whether the device is running Android 11 or higher
  DeviceInfoPlugin plugin = DeviceInfoPlugin();
  AndroidDeviceInfo android = await plugin.androidInfo;
  // Android < 11
  if (android.version.sdkInt < 33) {
    if (await Permission.storage.request().isGranted) {
      // Permission granted
    } else if (await Permission.storage.request().isPermanentlyDenied) {
      await openAppSettings();
    }
  }
  // Android > 11
  else {
    if (await Permission.manageExternalStorage.request().isGranted) {
      // Permission granted
    } else if (await Permission.manageExternalStorage
        .request()
        .isPermanentlyDenied) {
      await openAppSettings();
    } else if (await Permission.manageExternalStorage.request().isDenied) {
      // Permission denied
    }
  }
}

// ---------------------------------------------------------------------------
// Shared building blocks: every settings row renders through these, so all
// sections share one card shape, spacing and typography.
// ---------------------------------------------------------------------------

/// Section label above a group of tiles.
class _SettingsSectionHeader extends StatelessWidget {
  const _SettingsSectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return SectionLabel(
      title,
      padding: const EdgeInsets.only(bottom: 10, left: 2, top: 4),
    );
  }
}

/// Card wrapping an embedded control (dropdown, slider) with a bold label.
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

/// Tappable row with optional icon, subtitle and trailing element. Pass a
/// [busy] flag to swap the trailing chevron for a progress spinner.
class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.title,
    this.subtitle,
    this.icon,
    this.busy = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Widget resolvedTrailing = busy
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: scheme.secondary,
            ),
          )
        : Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          minTileHeight: 60,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          leading: icon != null
              ? Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.secondary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 19, color: scheme.secondary),
                )
              : null,
          title: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
          ),
          subtitle: subtitle != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                )
              : null,
          trailing: resolvedTrailing,
        ),
      ),
    );
  }
}

/// Switch row in the same card shape as [_SettingsTile].
class _SettingsSwitchTile extends StatelessWidget {
  const _SettingsSwitchTile({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: SwitchListTile(
          value: value,
          onChanged: onChanged,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          title: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                )
              : null,
        ),
      ),
    );
  }
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch useful providers
    final themeMode = ref.watch(themeModeProvider);
    final showManualDownload = ref.watch(showManualDownloadButtonProvider);
    final backgroundVerification = ref.watch(backgroundVerificationProvider);
    final fontSizeScale = ref.watch(fontSizeScaleProvider);
    final coverSizeScale = ref.watch(coverSizeScaleProvider);
    final l10n = AppLocalizations.of(context);

    MyLibraryDb dataBase = MyLibraryDb.instance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 7),
          child: Text(l10n.settingsTitle,
              style: Theme.of(context).textTheme.displayLarge),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SettingsSectionHeader(l10n.searchProvidersSection),
                    const _SearchProvidersWidget(),
                    _SettingsSectionHeader(l10n.libraryInstancesSection),
                    _SettingsTile(
                      title: l10n.mirrorsAndProviders,
                      icon: Icons.dns,
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const InstancesPage()));
                      },
                    ),
                    const SizedBox(height: 20),
                    _SettingsSectionHeader(l10n.appearanceSection),
                    _SettingsCard(
                      title: l10n.languageSetting,
                      child: _LanguageSelectorWidget(),
                    ),
                    _SettingsCard(
                      title: l10n.themeTitle,
                      child: DropdownButtonFormField<ThemeMode>(
                        key: ValueKey('theme-$themeMode'),
                        initialValue: themeMode,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        items: [
                          DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text(l10n.followSystem)),
                          DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text(l10n.lightTheme)),
                          DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text(l10n.darkTheme)),
                        ],
                        onChanged: (ThemeMode? val) {
                          if (val != null) {
                            ref.read(themeModeProvider.notifier).setTheme(val);
                          }
                        },
                      ),
                    ),
                    _SettingsCard(
                      title: l10n.fontSizeTitle,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.scaleValue(
                                      fontSizeScale.toStringAsFixed(1)),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(l10n.preview,
                                  textScaler: TextScaler.linear(fontSizeScale)),
                            ],
                          ),
                          Slider(
                            value: fontSizeScale,
                            min: 0.8,
                            max: 2.0,
                            divisions: 12,
                            label: fontSizeScale.toStringAsFixed(1),
                            onChanged: (val) {
                              ref.read(fontSizeScaleProvider.notifier).state =
                                  val;
                            },
                            onChangeEnd: (val) {
                              dataBase.savePreference(
                                  'fontSizeScale', val.toString());
                            },
                          ),
                        ],
                      ),
                    ),
                    _SettingsCard(
                      title: l10n.coverSizeTitle,
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              l10n.scaleValue(
                                  coverSizeScale.toStringAsFixed(1)),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Slider(
                            value: coverSizeScale,
                            min: 0.8,
                            max: 1.8,
                            divisions: 10,
                            label: coverSizeScale.toStringAsFixed(1),
                            onChanged: (val) {
                              ref.read(coverSizeScaleProvider.notifier).state =
                                  val;
                            },
                            onChangeEnd: (val) {
                              dataBase.savePreference(
                                  'coverSizeScale', val.toString());
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SettingsSectionHeader(l10n.generalSection),
                    FutureBuilder<dynamic>(
                      future: dataBase.getPreference('bookStorageDirectory'),
                      builder: (context, snapshot) {
                        String subtitle = l10n.storageLocationHint;
                        if (snapshot.hasData && snapshot.data is String) {
                          subtitle = snapshot.data as String;
                        }
                        return _SettingsTile(
                          title: l10n.storageLocation,
                          subtitle: subtitle,
                          icon: Icons.folder,
                          onTap: () async {
                            final currentDirectory = await dataBase
                                .getPreference('bookStorageDirectory');
                            String? pickedDirectory =
                                await pickBookStorageDirectory();
                            if (pickedDirectory == null) return;
                            await requestStoragePermission();

                            // Move the books from wherever they live now - the
                            // old code only moved them when leaving the internal
                            // default, so switching between two custom folders
                            // left every file behind and the library showed
                            // "File not found" on the next open.
                            if (currentDirectory != pickedDirectory) {
                              await moveLibraryFiles(
                                  currentDirectory, pickedDirectory);
                            }

                            await dataBase.savePreference(
                                'bookStorageDirectory', pickedDirectory);
                            await scanAndImportBooks(
                                pickedDirectory, dataBase, ref);
                            // ignore: unused_result
                            ref.refresh(myLibraryProvider);
                            // The FutureBuilder reads the db future directly, so
                            // rebuild manually to show the new path immediately.
                            (context as Element).markNeedsBuild();
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    _SettingsSectionHeader(l10n.readerSection),
                    const ReaderAppSetting(format: 'epub'),
                    const ReaderAppSetting(format: 'pdf'),
                    const SizedBox(height: 20),
                    _SettingsSectionHeader(l10n.advancedSection),
                    _SettingsSwitchTile(
                      title: l10n.manualDownloadButton,
                      subtitle: l10n.showManualDownloadHint,
                      value: showManualDownload,
                      onChanged: (val) {
                        ref
                            .read(showManualDownloadButtonProvider.notifier)
                            .state = val;
                        dataBase.savePreference(
                            'showManualDownloadButton', val);
                      },
                    ),
                    _SettingsSwitchTile(
                      title: l10n.backgroundVerification,
                      subtitle: l10n.backgroundVerificationHint,
                      value: backgroundVerification,
                      onChanged: (val) {
                        ref
                            .read(backgroundVerificationProvider.notifier)
                            .state = val;
                        WebviewChallengeSolver.headlessEnabled = val;
                        dataBase.savePreference(
                            'backgroundVerification', val ? 1 : 0);
                      },
                    ),
                    if (annasArchiveEnabled)
                      _SettingsTile(
                        title: l10n.donationKeyTitle,
                        subtitle: l10n.enterKeyForFasterDownloads,
                        icon: Icons.key,
                        onTap: () =>
                            _showDonationKeyDialog(context, ref, dataBase),
                      ),
                    const SizedBox(height: 20),
                    _SettingsSectionHeader(l10n.backupSection),
                    _BackupSettingsWidget(database: dataBase),
                    const SizedBox(height: 20),
                    _SettingsSectionHeader(l10n.updatesSection),
                    const _UpdateSettingsWidget(),
                    const SizedBox(height: 20),
                    _SettingsSectionHeader(l10n.aboutSection),
                    _SettingsTile(
                      title: l10n.aboutOpenlib,
                      icon: Icons.info_outline,
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const AboutPage()));
                      },
                    ),
                    _SettingsTile(
                      title: l10n.redoOnboarding,
                      subtitle: l10n.resetAppSetup,
                      icon: Icons.restart_alt,
                      onTap: () async {
                        // Clear relevant preferences
                        await dataBase.savePreference('onboardingCompleted', 0);

                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (context) => const OnboardingPage()),
                            (route) => false,
                          );
                        }
                      },
                    ),
                    _SettingsTile(
                      title: l10n.exportLogs,
                      subtitle: l10n.shareDiagnosticLogs,
                      icon: Icons.bug_report,
                      onTap: () async {
                        final l10n = AppLocalizations.of(context);
                        try {
                          await AppLogger().exportLogs();
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(l10n.failedExportLogs('$e'))),
                            );
                          }
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    FutureBuilder<PackageInfo>(
                      future: PackageInfo.fromPlatform(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          return Center(
                            child: Text(
                              l10n.versionLabel(
                                  '${snapshot.data!.version}+${snapshot.data!.buildNumber}'),
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showDonationKeyDialog(
      BuildContext context, WidgetRef ref, MyLibraryDb dataBase) {
    final dialogL10n = AppLocalizations.of(context);
    final currentKey = ref.read(donationKeyProvider);
    final controller = TextEditingController(text: currentKey);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context).donationKeyDialog),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: dialogL10n.enterYourKey,
            helperText: dialogL10n.donationKeyHelper,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogL10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final newKey = controller.text.trim();
              ref.read(donationKeyProvider.notifier).state = newKey;
              dataBase.savePreference('donationKey', newKey);
              Navigator.pop(dialogContext);
            },
            child: Text(dialogL10n.save),
          ),
        ],
      ),
    );
  }
}

// Update settings widget with prerelease toggle and check button
class _UpdateSettingsWidget extends StatefulWidget {
  const _UpdateSettingsWidget();

  @override
  State<_UpdateSettingsWidget> createState() => _UpdateSettingsWidgetState();
}

class _UpdateSettingsWidgetState extends State<_UpdateSettingsWidget> {
  final UpdateCheckerService _updateChecker = UpdateCheckerService();
  bool _includePrereleases = false;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final value = await _updateChecker.getIncludePrereleases();
    if (mounted) {
      setState(() {
        _includePrereleases = value;
      });
    }
  }

  Future<void> _checkForUpdates() async {
    final updateL10n = AppLocalizations.of(context);
    setState(() {
      _isChecking = true;
    });

    try {
      final result = await _updateChecker.checkForUpdates(
        includePrereleases: _includePrereleases,
      );

      if (!mounted) return;

      if (result.updateAvailable && result.latestRelease != null) {
        await _updateChecker.showUpdateDialog(context, result.latestRelease!);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(updateL10n.onLatestVersion(result.currentVersion)),
            backgroundColor: Theme.of(context).colorScheme.inverseSurface,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updateL10n.failedCheckUpdates(e.toString()),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
          backgroundColor: Theme.of(context).colorScheme.errorContainer,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        _SettingsSwitchTile(
          title: l10n.includeBetaUpdates,
          subtitle: l10n.getPreReleaseVersions,
          value: _includePrereleases,
          onChanged: (bool value) async {
            setState(() {
              _includePrereleases = value;
            });
            await _updateChecker.setIncludePrereleases(value);
          },
        ),
        _SettingsTile(
          title: l10n.checkForUpdates,
          icon: Icons.refresh,
          busy: _isChecking,
          onTap: _isChecking ? null : _checkForUpdates,
        ),
      ],
    );
  }
}

/// Toggles which catalogs the search fans out to. Disabling the last
/// source is refused - there is nothing to search without one.
class _SearchProvidersWidget extends ConsumerWidget {
  const _SearchProvidersWidget();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(searchProviderToggles);

    return enabled.when(
      data: (enabledIds) {
        final manager = SearchManager();
        return Column(
          children: [
            for (final provider in [
              if (isSearchProviderSupported(SearchProviderId.annasArchive))
                (
                  SearchProviderId.annasArchive,
                  "Anna's Archive",
                  l10n.providerSourceOriginal
                ),
              (
                SearchProviderId.libgen,
                'Library Genesis',
                l10n.providerLibgenCatalog
              ),
              (
                SearchProviderId.zlibrary,
                'Z-Library',
                l10n.providerZlibMirrors
              ),
              (SearchProviderId.welib, 'WeLib', l10n.welibProviderDescription),
            ])
              _SettingsSwitchTile(
                title: provider.$2,
                subtitle: provider.$3,
                value: enabledIds.contains(provider.$1),
                onChanged: (on) async {
                  if (!on && enabledIds.length == 1) {
                    showSnackBar(
                        context: context, message: l10n.atLeastOneSource);
                    return;
                  }
                  await manager.setProviderEnabled(provider.$1, on);
                  // ignore: unused_result
                  ref.refresh(searchProviderToggles);
                },
              ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
    );
  }
}

/// Export/import the whole app state: settings, saved books, reading
/// positions, instances. One JSON file, shareable or pickable.
class _BackupSettingsWidget extends ConsumerWidget {
  const _BackupSettingsWidget({required this.database});

  final MyLibraryDb database;

  Future<void> _export(BuildContext context) async {
    final service = BackupService(database: database);
    final exportL10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final json = await service.createBackupJson();
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .replaceAll('.', '-');
      final fileName = 'openlib_backup_$timestamp.json';

      if (PlatformUtils.isDesktop) {
        final target = await FilePicker.saveFile(
          dialogTitle: exportL10n.saveBackupTitle,
          fileName: fileName,
          type: FileType.custom,
          allowedExtensions: ['json'],
          bytes: Uint8List.fromList(utf8.encode(json)),
        );
        if (target == null) return;
        if (context.mounted) {
          showSnackBar(
              context: context,
              message: AppLocalizations.of(context).backupSaved);
        }
      } else {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/$fileName');
        await file.writeAsString(json);
        await SharePlus.instance.share(ShareParams(
          files: [XFile(file.path)],
          text: exportL10n.backupShareText,
        ));
      }
    } catch (e) {
      messenger.showSnackBar(
          SnackBar(content: Text(exportL10n.failedExportBackup('$e'))));
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final service = BackupService(database: database);
    final importL10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final files = await FilePicker.pickFiles(
        dialogTitle: importL10n.pickBackupFile,
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      final path = files.single.path;
      if (path == null) return;

      final restored = await service.restoreBackupFile(path);
      if (!restored) {
        if (context.mounted) {
          showSnackBar(context: context, message: importL10n.notABackup);
        }
        return;
      }
      // Imported preferences/instances must reach the live UI.
      // ignore: unused_result
      ref.refresh(myLibraryProvider);
      // ignore: unused_result
      ref.refresh(searchProviderToggles);
      if (context.mounted) {
        showSnackBar(
            context: context,
            message: AppLocalizations.of(context).backupRestored);
      }
    } catch (e) {
      messenger.showSnackBar(
          SnackBar(content: Text(importL10n.failedImportBackup('$e'))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _SettingsTile(
          title: AppLocalizations.of(context).exportBackupTitle,
          subtitle: AppLocalizations.of(context).exportBackupSubtitle,
          icon: Icons.file_upload_outlined,
          onTap: () => _export(context),
        ),
        _SettingsTile(
          title: AppLocalizations.of(context).importBackupTitle,
          subtitle: AppLocalizations.of(context).importBackupSubtitle,
          icon: Icons.file_download_outlined,
          onTap: () => _import(context, ref),
        ),
      ],
    );
  }
}

// ====================================================================
// LANGUAGE SELECTOR
// Dropdown that pins the app to one of the supported locales, or
// follows the system default. Choice persists in the preferences
// table under the 'locale' key.
// ====================================================================
class _LanguageSelectorWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeOverrideProvider);
    final l10n = AppLocalizations.of(context);

    // Native display names: a French user should see 'Francais' even
    // while the app still renders in English.
    const nativeNames = {
      'en': 'English',
      'de': 'Deutsch',
      'fr': 'Français',
      'es': 'Español',
      'ru': 'Русский',
      'pt': 'Português (Brasil)',
      'zh': '简体中文',
    };

    return DropdownButtonFormField<Locale?>(
      initialValue: locale,
      isExpanded: true,
      decoration: const InputDecoration(
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
      items: [
        DropdownMenuItem(
          value: null,
          child: Text(l10n.systemLanguage),
        ),
        ...AppLocalizations.supportedLocales.map(
          (loc) => DropdownMenuItem(
            value: loc,
            child: Text(nativeNames[loc.languageCode] ?? loc.languageCode),
          ),
        ),
      ],
      onChanged: (Locale? val) {
        ref.read(localeOverrideProvider.notifier).state = val;
        MyLibraryDb.instance
            .savePreference('locale', val?.languageCode ?? '')
            .catchError((_) => 0);
      },
    );
  }
}
