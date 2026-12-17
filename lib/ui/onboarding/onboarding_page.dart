import 'dart:io';

import 'package:flutter/material.dart';
import 'package:openlib/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/core/sources.dart';
import 'package:openlib/main.dart' show MainScreen;
import 'package:openlib/services/database.dart';
import 'package:openlib/services/files.dart';
import 'package:openlib/state/state.dart';
import 'package:openlib/ui/components/ui_kit.dart';
import 'package:openlib/ui/settings_page.dart' show scanAndImportBooks;
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _storagePath = '';
  bool _enableAutoUpdate = true;
  bool _enableBetaUpdates = false;
  bool _enableNotifications = false;
  final TextEditingController _donationKeyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDefaultStorage();
    _loadDonationKey();
    _loadBetaUpdatesPref();
  }

  Future<void> _loadBetaUpdatesPref() async {
    final db = MyLibraryDb.instance;
    try {
      final value = await db.getPreference('includePrereleaseUpdates');
      if (mounted) {
        setState(() {
          _enableBetaUpdates = value == 1;
        });
      }
    } catch (_) {
      // default false
    }
  }

  Future<void> _loadDonationKey() async {
    if (!annasArchiveEnabled) return;
    final db = MyLibraryDb.instance;
    final key = await db.getPreference('donationKey');
    if (key != null && key.isNotEmpty) {
      if (mounted) {
        setState(() {
          _donationKeyController.text = key;
        });
        ref.read(donationKeyProvider.notifier).state = key;
      }
    }
  }

  Future<void> _loadDefaultStorage() async {
    try {
      final path = await getBookStorageDefaultDirectory;
      if (mounted) {
        setState(() {
          _storagePath = path;
        });
      }
    } catch (e) {
      // ignore
    }
  }

  void _nextPage() {
    if (_currentPage == 1 && _storagePath.isEmpty) {
      // Force storage selection
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(AppLocalizations.of(context).selectStorageToContinue)),
      );
      return;
    }

    // Page count adjusted for platform
    final platformPages = (Platform.isAndroid || Platform.isIOS) ? 7 : 6;

    if (_currentPage < platformPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    final db = MyLibraryDb.instance;
    await db.savePreference('onboardingCompleted', 1);
    await db.savePreference('bookStorageDirectory', _storagePath);
    await db.savePreference('enableAutoUpdate', _enableAutoUpdate ? 1 : 0);
    await db.savePreference(
        'includePrereleaseUpdates', _enableBetaUpdates ? 1 : 0);
    if (annasArchiveEnabled) {
      await db.savePreference('donationKey', _donationKeyController.text);
    }

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    }
  }

  Future<void> _selectStorage() async {
    String? pickedDirectory = await pickBookStorageDirectory();
    if (pickedDirectory != null) {
      // If we are selecting a new path, we should probably check permissions if android
      if (Platform.isAndroid) {
        var status = await Permission.storage.status;
        if (!status.isGranted) {
          await Permission.storage.request();
        }
        if (await Permission.manageExternalStorage.status.isDenied) {
          await Permission.manageExternalStorage.request();
        }
      }

      setState(() {
        _storagePath = pickedDirectory;
      });

      // Scan new directory
      if (mounted) {
        final db = MyLibraryDb.instance;
        await scanAndImportBooks(_storagePath, db, ref);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Only show notification page on mobile
    final showNotificationPage = Platform.isAndroid || Platform.isIOS;
    final displayPages = [
      _buildWelcomePage(),
      _buildStoragePage(),
      _buildUpdatePage(),
      _buildDonationPage(),
      _buildSponsorPage(),
      if (showNotificationPage) _buildNotificationPage(),
      _buildThemePage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                children: displayPages,
              ),
            ),
            _buildBottomBar(displayPages.length),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(int pageCount) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stepInfo = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.onboardingStep(_currentPage + 1, pageCount),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(pageCount, (index) {
                  final active = _currentPage == index;
                  return AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 5),
                    width: active ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active ? scheme.secondary : scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
          );
          final nextButton = ElevatedButton(
            onPressed: _nextPage,
            child: Text(
                _currentPage == pageCount - 1 ? l10n.getStarted : l10n.next),
          );
          if (constraints.maxWidth < 280) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                stepInfo,
                const SizedBox(height: 12),
                nextButton,
              ],
            );
          }
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [stepInfo, nextButton],
          );
        },
      ),
    );
  }

  Widget _pageShell({
    required IconData icon,
    required String title,
    required Widget child,
    Color? iconColor,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight =
            constraints.maxHeight > 56 ? constraints.maxHeight - 56 : 0.0;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: (iconColor ?? scheme.secondary)
                            .withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon,
                          size: 40, color: iconColor ?? scheme.secondary),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      title,
                      style:
                          Theme.of(context).textTheme.headlineLarge?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    child,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomePage() {
    final l10n = AppLocalizations.of(context);
    return _pageShell(
      icon: Icons.library_books_rounded,
      title: l10n.welcomeTitle,
      child: Text(
        l10n.welcomeSubtitle,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildStoragePage() {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return _pageShell(
      icon: Icons.folder_open_rounded,
      iconColor: scheme.onSurface,
      title: l10n.whereToStoreBooks,
      child: Column(
        children: [
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.folder_rounded,
                    size: 20, color: scheme.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _storagePath.isEmpty ? l10n.noPathSelected : _storagePath,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _selectStorage,
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: Text(l10n.selectFolder),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.storageScanNote,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdatePage() {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return _pageShell(
      icon: Icons.system_update_rounded,
      iconColor: scheme.onSurface,
      title: l10n.automaticUpdates,
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            SwitchListTile(
              title: Text(l10n.enableAutoUpdates),
              subtitle: Text(l10n.autoUpdatesFdroidNote),
              value: _enableAutoUpdate,
              onChanged: (val) async {
                setState(() {
                  _enableAutoUpdate = val;
                });
                if (val && Platform.isAndroid) {
                  // Request install permission if they enable it
                  final status = await Permission.requestInstallPackages.status;
                  if (!status.isGranted) {
                    await Permission.requestInstallPackages.request();
                  }
                }
              },
            ),
            const Divider(),
            SwitchListTile(
              title: Text(l10n.enableBetaUpdatesOnboarding),
              subtitle: Text(l10n.betaUpdatesNote),
              value: _enableBetaUpdates,
              onChanged: (val) async {
                setState(() {
                  _enableBetaUpdates = val;
                });
                final db = MyLibraryDb.instance;
                await db.savePreference(
                    'includePrereleaseUpdates', val ? 1 : 0);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonationPage() {
    if (!annasArchiveEnabled) return _buildAnnaShutdownPage();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return _pageShell(
      icon: Icons.favorite_rounded,
      iconColor: scheme.error,
      title: l10n.supportAnnasArchive,
      child: Column(
        children: [
          Text(
            l10n.donationPitch,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _donationKeyController,
            decoration: InputDecoration(
              labelText: l10n.annasSecretKey,
            ),
            onChanged: (value) {
              ref.read(donationKeyProvider.notifier).state = value;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAnnaShutdownPage() {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return _pageShell(
      icon: Icons.heart_broken,
      iconColor: scheme.error,
      title: l10n.annaShutdownTitle,
      child: AppCard(
        padding: const EdgeInsets.all(16),
        borderColor: scheme.error.withValues(alpha: 0.35),
        color: scheme.errorContainer.withValues(alpha: 0.35),
        child: Text(
          l10n.annaShutdownBody,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: scheme.onSurface,
                height: 1.5,
              ),
        ),
      ),
    );
  }

  Widget _buildSponsorPage() {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return _pageShell(
      icon: Icons.code_rounded,
      iconColor: scheme.onSurface,
      title: l10n.supportThisApp,
      child: Column(
        children: [
          Text(
            l10n.sponsorPitch,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () =>
                launchUrl(Uri.parse('https://github.com/sponsors/warreth')),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: Text(l10n.sponsorOnGithub),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationPage() {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return _pageShell(
      icon: Icons.notifications_rounded,
      iconColor: scheme.onSurface,
      title: l10n.stayUpdated,
      child: AppCard(
        padding: EdgeInsets.zero,
        child: SwitchListTile(
          title: Text(l10n.enableNotifications),
          subtitle: Text(l10n.notifyOnComplete),
          value: _enableNotifications,
          onChanged: (val) async {
            setState(() {
              _enableNotifications = val;
            });
            if (val) {
              await Permission.notification.request();
            }
          },
        ),
      ),
    );
  }

  Widget _buildThemePage() {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final mode = ref.watch(themeModeProvider);
    return _pageShell(
      icon: Icons.palette_rounded,
      iconColor: scheme.onSurface,
      title: l10n.chooseTheme,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 124),
              child: _ThemeCard(
                  title: l10n.lightThemeShort,
                  icon: Icons.light_mode_rounded,
                  selected: mode == ThemeMode.light,
                  onTap: () {
                    ref
                        .read(themeModeProvider.notifier)
                        .setTheme(ThemeMode.light);
                  }),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 124),
              child: _ThemeCard(
                  title: l10n.darkThemeShort,
                  icon: Icons.dark_mode_rounded,
                  selected: mode == ThemeMode.dark,
                  onTap: () {
                    ref
                        .read(themeModeProvider.notifier)
                        .setTheme(ThemeMode.dark);
                  }),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Material(
        color: selected
            ? scheme.secondary.withValues(alpha: 0.10)
            : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.secondary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: double.infinity,
            height: 116,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 30,
                  color: selected ? scheme.secondary : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                ),
                if (selected) ...[
                  const SizedBox(height: 6),
                  Icon(Icons.check_circle_rounded,
                      size: 16, color: scheme.secondary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
