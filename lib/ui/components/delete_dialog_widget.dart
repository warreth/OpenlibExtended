// Flutter imports:
import 'package:flutter/material.dart';
import 'package:openlib/l10n/app_localizations.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:openlib/state/state.dart' show FileName, deleteFileFromMyLib;
import 'package:openlib/ui/components/snack_bar_widget.dart';

class ShowDeleteDialog extends ConsumerWidget {
  final String id;
  final String format;
  final String? fileName;
  final Function onDelete;

  const ShowDeleteDialog(
      {super.key,
      required this.id,
      required this.format,
      this.fileName,
      required this.onDelete});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
      title: Text(l10n.deleteBook),
      content: Text(
        l10n.deletePermanentWarning,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () {
            ref.read(deleteFileFromMyLib(
                FileName(md5: id, format: format, fileName: fileName)));
            Navigator.of(context).pop();
            showSnackBar(context: context, message: l10n.bookDeleted);
            onDelete();
          },
          child: Text(l10n.delete),
        ),
      ],
    );
  }
}
