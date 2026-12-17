// Flutter imports:
import 'package:flutter/material.dart';
import 'package:openlib/l10n/app_localizations.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';

// Project imports:
import 'package:openlib/services/files.dart' show getFilePath;
import 'package:openlib/ui/components/delete_dialog_widget.dart';
import 'package:openlib/ui/components/snack_bar_widget.dart';
import 'package:openlib/ui/epub_viewer.dart' show launchEpubViewer;
import 'package:openlib/ui/pdf_viewer.dart' show launchPdfViewer;

class FileOpenAndDeleteButtons extends ConsumerWidget {
  final String id;
  final String format;
  final String? fileName;
  final Function onDelete;

  const FileOpenAndDeleteButtons(
      {super.key,
      required this.id,
      required this.format,
      this.fileName,
      required this.onDelete});

  // Get actual filename - uses fileName if provided, otherwise falls back to id.format
  String get actualFileName => fileName ?? "$id.$format";

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(top: 21, bottom: 21),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton(
            style: TextButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                foregroundColor: Theme.of(context).colorScheme.onSecondary,
                minimumSize: const Size(44, 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                textStyle: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontSize: 13, fontWeight: FontWeight.w800)),
            onPressed: () async {
              final normalizedFormat = format.trim().toLowerCase();
              if (normalizedFormat == 'pdf') {
                await launchPdfViewer(
                    fileName: actualFileName, context: context, ref: ref);
              } else if (normalizedFormat == 'epub') {
                await launchEpubViewer(
                    fileName: actualFileName, context: context, ref: ref);
              } else {
                await openCbrAndCbz(fileName: actualFileName, context: context);
              }
            },
            child: Text(AppLocalizations.of(context).open),
          ),
          const SizedBox(
            width: 10,
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              side: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .error
                      .withValues(alpha: 0.5)),
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              textStyle: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontSize: 13, fontWeight: FontWeight.w800),
            ),
            onPressed: () {
              showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (BuildContext context) {
                    return ShowDeleteDialog(
                      id: id,
                      format: format,
                      fileName: fileName,
                      onDelete: onDelete,
                    );
                  });
            },
            child: Text(AppLocalizations.of(context).delete),
          ),
        ],
      ),
    );
  }
}

Future<void> openCbrAndCbz(
    {required String fileName, required BuildContext context}) async {
  final l10n = AppLocalizations.of(context);
  try {
    String path = await getFilePath(fileName);
    await OpenFile.open(path, linuxByProcess: true);
  } catch (e) {
    // ignore: avoid_print
    // print(e);
    // ignore: use_build_context_synchronously
    showSnackBar(context: context, message: l10n.unableToOpenFile);
  }
}
