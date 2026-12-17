import 'package:flutter/material.dart';
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/ui/themes.dart';

class ReaderHelpOverlay extends StatelessWidget {
  final VoidCallback onDismiss;
  final bool isDesktop;

  const ReaderHelpOverlay({
    super.key,
    required this.onDismiss,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final onScrim = AppColors.paper;
    final onScrimMuted = onScrim.withValues(alpha: 0.72);
    return SizedBox.expand(
      child: Material(
        color: Colors.black.withValues(alpha: 0.85),
        child: InkWell(
          onTap: onDismiss,
          child: SafeArea(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 12,
                  right: 12,
                  child: IconButton(
                    tooltip: l10n.close,
                    icon: Icon(Icons.close_rounded, color: onScrim, size: 28),
                    onPressed: onDismiss,
                  ),
                ),
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.menu_book_rounded, color: onScrim, size: 54),
                      const SizedBox(height: 16),
                      Text(
                        l10n.readerHelpTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: onScrim,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Wrap(
                        spacing: 32,
                        runSpacing: 24,
                        alignment: WrapAlignment.center,
                        children: [
                          _HelpItem(
                            icon: isDesktop
                                ? Icons.keyboard_rounded
                                : Icons.touch_app_rounded,
                            title: isDesktop
                                ? l10n.readerHelpKeys
                                : l10n.readerHelpTapSides,
                            subtitle: isDesktop
                                ? l10n.readerHelpKeysBody
                                : l10n.readerHelpTapSidesBody,
                            color: onScrim,
                            mutedColor: onScrimMuted,
                          ),
                          _HelpItem(
                            icon: Icons.zoom_in_rounded,
                            title: l10n.readerHelpZoom,
                            subtitle: isDesktop
                                ? l10n.readerHelpZoomDesktop
                                : l10n.readerHelpZoomMobile,
                            color: onScrim,
                            mutedColor: onScrimMuted,
                          ),
                          _HelpItem(
                            icon: isDesktop
                                ? Icons.toc_rounded
                                : Icons.swipe_rounded,
                            title: l10n.readerHelpMenu,
                            subtitle: isDesktop
                                ? l10n.readerHelpMenuDesktop
                                : l10n.readerHelpMenuMobile,
                            color: onScrim,
                            mutedColor: onScrimMuted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),
                      OutlinedButton(
                        onPressed: onDismiss,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: onScrim),
                          foregroundColor: onScrim,
                          minimumSize: const Size(44, 48),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 36, vertical: 14),
                        ),
                        child: Text(l10n.gotIt),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  const _HelpItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.mutedColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 156,
      child: Column(
        children: [
          Icon(icon, color: mutedColor, size: 36),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
