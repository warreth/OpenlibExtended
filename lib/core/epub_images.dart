// Package imports:
import 'package:epubx/epubx.dart';

/// Adds the path variants `epub_view` may look an image up by.
///
/// The reader strips `../` from an `<img src>` and indexes
/// `Content.Images` directly. Books whose OPF root is `OEBPS/` store
/// the same image as `OEBPS/Images/x.jpeg` and write `../Images/x.jpeg`
/// in the chapter, so the lookup returned null and the chapter failed
/// to render. Alias every suffix of each key, with and without `./`
/// and `/`, instead of changing the reader package.
void addEpubImageAliases(EpubBook book) {
  final images = book.Content?.Images;
  if (images == null || images.isEmpty) return;

  final aliases = <String, EpubByteContentFile>{};
  for (final entry in images.entries) {
    final key = entry.key.replaceAll('\\', '/');
    final segments = key.split('/').where((s) => s.isNotEmpty).toList();
    for (var i = 0; i < segments.length; i++) {
      final suffix = segments.sublist(i).join('/');
      aliases.putIfAbsent(suffix, () => entry.value);
      aliases.putIfAbsent('./$suffix', () => entry.value);
      aliases.putIfAbsent('/$suffix', () => entry.value);
    }
  }
  for (final entry in aliases.entries) {
    images.putIfAbsent(entry.key, () => entry.value);
  }
}
