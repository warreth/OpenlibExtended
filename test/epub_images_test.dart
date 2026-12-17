// Regression test for issue #124: an EPUB whose chapters reference
// images as `../Images/x.jpeg` while the OPF root is `OEBPS/` stores
// them as `OEBPS/Images/x.jpeg`. epub_view strips the `../` and indexes
// Content.Images directly, so the lookup returned null and the chapter
// failed to render after the front matter.

// Dart imports:
import 'dart:convert';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Package imports:
import 'package:archive/archive.dart';
import 'package:epub_view/epub_view.dart';
import 'package:epubx/epubx.dart';

// Project imports:
import 'package:openlib/core/epub_images.dart';

/// A 1x1 transparent PNG.
final Uint8List _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
  '+A8AAQUBAScY42YAAAAASUVORK5CYII=',
);

Uint8List _epubWithRootImage() {
  final archive = Archive();
  archive.addFile(ArchiveFile('mimetype', 20, 'application/epub+zip'.codeUnits)
    ..compression = CompressionType.none);
  archive.addFile(ArchiveFile.string('META-INF/container.xml', '''
<?xml version="1.0"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
  <rootfiles>
    <rootfile full-path="content.opf" media-type="application/oebps-package+xml"/>
  </rootfiles>
</container>'''));
  archive.addFile(ArchiveFile.string('content.opf', '''
<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="2.0" unique-identifier="bookid">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:identifier id="bookid">urn:uuid:0d3f1a5a-9d0a-4d0e-a4e9-6b6e6f6f6e6e</dc:identifier>
    <dc:title>Rooted Images</dc:title>
    <dc:language>en</dc:language>
  </metadata>
  <manifest>
    <item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml"/>
    <item id="chapter" href="OEBPS/Text/chapter1.xhtml" media-type="application/xhtml+xml"/>
    <item id="pic" href="OEBPS/Images/pic.png" media-type="image/png"/>
  </manifest>
  <spine toc="ncx">
    <itemref idref="chapter"/>
  </spine>
</package>'''));
  archive.addFile(ArchiveFile.string('toc.ncx', '''
<?xml version="1.0" encoding="UTF-8"?>
<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">
  <head><meta name="dtb:uid" content="urn:uuid:0d3f1a5a-9d0a-4d0e-a4e9-6b6e6f6f6e6e"/></head>
  <docTitle><text>Rooted Images</text></docTitle>
  <navMap>
    <navPoint id="n1" playOrder="1">
      <navLabel><text>Chapter 1</text></navLabel>
      <content src="OEBPS/Text/chapter1.xhtml"/>
    </navPoint>
  </navMap>
</ncx>'''));
  archive.addFile(ArchiveFile.string('OEBPS/Text/chapter1.xhtml', '''
<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml">
  <head><title>Chapter 1</title></head>
  <body>
    <p>Chapter one text.</p>
    <img src="../Images/pic.png" alt=""/>
  </body>
</html>'''));
  archive.addFile(ArchiveFile('OEBPS/Images/pic.png', _pixel.length, _pixel));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  test('root-relative image paths resolve after the aliases are added',
      () async {
    final book = await EpubReader.readBook(_epubWithRootImage());

    expect(book.Content!.Images!.containsKey('Images/pic.png'), isFalse,
        reason: 'the chapter lookup URL does not match the OPF-rooted key');

    addEpubImageAliases(book);

    expect(book.Content!.Images!.containsKey('Images/pic.png'), isTrue);
    expect(book.Content!.Images!.containsKey('pic.png'), isTrue);
    expect(book.Content!.Images!.containsKey('OEBPS/Images/pic.png'), isTrue);
  });

  test('adding aliases twice is harmless', () async {
    final book = await EpubReader.readBook(_epubWithRootImage());
    final before = book.Content!.Images!.length;

    addEpubImageAliases(book);
    addEpubImageAliases(book);

    expect(book.Content!.Images!.length, greaterThanOrEqualTo(before));
    expect(book.Content!.Images!.containsKey('Images/pic.png'), isTrue);
  });

  testWidgets('a root-relative image no longer breaks the chapter',
      (tester) async {
    final book = await EpubReader.readBook(_epubWithRootImage());
    addEpubImageAliases(book);
    final controller = EpubController(document: Future.value(book));

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: EpubView(controller: controller)),
    ));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(controller.isBookLoaded.value, isTrue);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
  });
}
