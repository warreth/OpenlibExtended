// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:openlib/core/sources.dart';
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/instance_manager.dart';
import 'package:openlib/state/state.dart';
import 'package:openlib/ui/components/ui_kit.dart';
import 'package:openlib/ui/themes.dart';

/// Settings > Mirrors.
///
/// Every mirror the app can talk to, per service, exactly as
/// open-slum.org reports it - the app hardcodes no mirror URLs. Each row
/// shows SLUM's status, the protection gate and its latency, and can be
/// switched off. Ordering is automatic by default (easiest protection
/// first, then fastest); flipping the switch to manual lets the user
/// drag the order themselves. A mirror SLUM reports DOWN is shown greyed
/// out and is never contacted.
class InstancesPage extends ConsumerStatefulWidget {
  const InstancesPage({super.key});

  @override
  ConsumerState<InstancesPage> createState() => _InstancesPageState();
}

class _InstancesPageState extends ConsumerState<InstancesPage> {
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    // The manager persists the mode; the switch must show the value the
    // manager will actually apply, or a restart in manual mode displays
    // "Automatic mirror order" while using the user's pinned order.
    ref.read(instanceManagerProvider).isAutoMode().then((auto) {
      if (mounted && auto != ref.read(instanceAutoModeProvider)) {
        ref.read(instanceAutoModeProvider.notifier).state = auto;
      }
    });
  }

  static const _serviceOrder = [
    MirrorService.libgen,
    MirrorService.zlibrary,
    MirrorService.welib,
    if (annasArchiveEnabled) MirrorService.annasArchive,
  ];

  static const _serviceTitles = {
    MirrorService.libgen: 'Library Genesis',
    MirrorService.zlibrary: 'Z-Library',
    MirrorService.welib: 'WeLib',
    MirrorService.annasArchive: "Anna's Archive",
  };

  String _serviceSubtitle(AppLocalizations l10n, MirrorService service) {
    switch (service) {
      case MirrorService.libgen:
        return l10n.providerLibgenCatalog;
      case MirrorService.zlibrary:
        return l10n.providerZlibMirrors;
      case MirrorService.welib:
        return l10n.welibProviderDescription;
      case MirrorService.annasArchive:
        return l10n.providerSourceOriginal;
    }
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      final result = await ref.read(instanceManagerProvider).refresh();
      if (!mounted) return;
      for (final service in _serviceOrder) {
        ref.invalidate(serviceInstancesProvider(service));
      }
      if (!result.hasMirrorList) {
        // Nothing is known - saying "up to date" would claim the empty
        // list is SLUM's answer.
        messenger.showSnackBar(SnackBar(
          content: Text(l10n.mirrorListUnavailable),
        ));
        return;
      }
      messenger.showSnackBar(SnackBar(
        content: Text(result.changes.isEmpty
            ? l10n.mirrorListUpToDate
            : l10n.mirrorListUpdated(result.changes.length)),
        duration: const Duration(seconds: 2),
      ));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.mirrorRefreshFailed('$e')),
      ));
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final autoMode = ref.watch(instanceAutoModeProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mirrorsTitle),
        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _buildModeCard(autoMode),
                for (final service in _serviceOrder) ...[
                  _sectionHeader(context, service),
                  _serviceList(service, autoMode),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 10, 2, 24),
                  child: Text(
                    l10n.mirrorSourceNote,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.45,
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

  Widget _buildModeCard(bool autoMode) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: 8),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        value: autoMode,
        onChanged: (value) async {
          await ref.read(instanceManagerProvider).setAutoMode(value);
          ref.read(instanceAutoModeProvider.notifier).state = value;
          for (final service in _serviceOrder) {
            ref.invalidate(serviceInstancesProvider(service));
          }
        },
        title: Text(
          l10n.automaticMirrorOrder,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
        ),
        subtitle: Text(autoMode
            ? l10n.automaticMirrorOrderSubtitle
            : l10n.manualMirrorOrderSubtitle),
        secondary: Icon(
          autoMode ? Icons.auto_awesome : Icons.touch_app_rounded,
          color: scheme.secondary,
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, MirrorService service) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 16, 2, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(_serviceTitles[service] ?? service.name),
          const SizedBox(height: 4),
          Text(
            _serviceSubtitle(l10n, service),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _serviceList(MirrorService service, bool autoMode) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(serviceInstancesProvider(service));

    return async.when(
      data: (views) {
        if (views.isEmpty) {
          return AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.cloud_off_rounded),
              title: Text(l10n.noMirrorsReported),
              subtitle: Text(l10n.noMirrorsReportedSubtitle),
              trailing: IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: l10n.refreshLibraryTooltip,
                onPressed: _refresh,
              ),
            ),
          );
        }
        return AppCard(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            children: [
              for (var i = 0; i < views.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 48,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                _mirrorTile(service, views[i], i, views.length, autoMode),
              ],
            ],
          ),
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: AppLoadingState(compact: true),
      ),
      error: (error, _) => AppCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: Icon(Icons.error_outline_rounded,
              color: Theme.of(context).colorScheme.error),
          title: Text(l10n.couldNotLoadMirrors),
          subtitle: Text('$error'),
        ),
      ),
    );
  }

  Widget _mirrorTile(MirrorService service, InstanceView view, int index,
      int total, bool autoMode) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final site = view.site;
    final down = site.isDown;

    return Opacity(
      opacity: down ? 0.55 : 1,
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        leading: _statusDot(site.status),
        title: Text(
          site.host,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
                decoration: down ? TextDecoration.lineThrough : null,
              ),
        ),
        subtitle: Text(
          [
            site.status.name.toUpperCase(),
            if (site.protection != Protection.none) site.protection.label,
            if (site.latencyMs != null) '${site.latencyMs}ms',
            if (down) 'reported down - never contacted',
          ].join(' · '),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!autoMode) ...[
              IconButton(
                icon: const Icon(Icons.keyboard_arrow_up_rounded),
                iconSize: 20,
                tooltip: l10n.moveUp,
                onPressed: index == 0
                    ? null
                    : () async {
                        await ref
                            .read(instanceManagerProvider)
                            .move(service, site.host, -1);
                        ref.invalidate(serviceInstancesProvider(service));
                      },
              ),
              IconButton(
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                iconSize: 20,
                tooltip: l10n.moveDown,
                onPressed: index == total - 1
                    ? null
                    : () async {
                        await ref
                            .read(instanceManagerProvider)
                            .move(service, site.host, 1);
                        ref.invalidate(serviceInstancesProvider(service));
                      },
              ),
            ],
            Switch(
              value: view.enabled && !down,
              onChanged: down
                  ? null
                  : (value) async {
                      await ref
                          .read(instanceManagerProvider)
                          .setEnabled(service, site.host, value);
                      ref.invalidate(serviceInstancesProvider(service));
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusDot(SlumStatus status) {
    final (color, icon) = switch (status) {
      SlumStatus.up => (const Color(0xFF1D6B3E), Icons.check_circle_rounded),
      SlumStatus.degraded => (
          const Color(0xFF8A4B00),
          Icons.error_outline_rounded
        ),
      SlumStatus.protected => (const Color(0xFF1D4F91), Icons.shield_rounded),
      SlumStatus.down => (const Color(0xFFB3261E), Icons.cancel_rounded),
      SlumStatus.unknown => (
          const Color(0xFF6B665E),
          Icons.help_outline_rounded
        ),
    };
    return Builder(
      builder: (context) => Icon(
        icon,
        color: Theme.of(context).brightness == Brightness.dark
            ? switch (status) {
                SlumStatus.up => context.successColor,
                SlumStatus.degraded => context.warningColor,
                SlumStatus.protected => context.infoColor,
                SlumStatus.down => Theme.of(context).colorScheme.error,
                SlumStatus.unknown =>
                  Theme.of(context).colorScheme.onSurfaceVariant,
              }
            : color,
      ),
    );
  }
}
