/*
Copyright 2022-2027 Victor Carreras

This file is part of Drag-PDF.

Drag-PDF is free software: you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any
later version.

Drag-PDF is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied
warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR
PURPOSE. See the GNU Lesser General Public License for more
details.

You should have received a copy of the GNU Lesser General
Public License along with Drag-PDF. If not, see
<https://www.gnu.org/licenses/>.
*/
import 'dart:io';

import 'package:drag_pdf/document_utils/recent_items.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory directory;
  late RecentItems recents;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('recents');
    recents = RecentItems(
      pdfDirectory: () async => directory,
      indexDirectory: () async => directory,
    );
  });

  tearDown(() => directory.delete(recursive: true));

  Future<String> create(String name) async {
    final file = await File(p.join(directory.path, name)).create();
    return file.path;
  }

  Future<List<String>> names() async => [
    for (final recent in await recents.load()) p.basename(recent.path),
  ];

  test('lists the newest first, without repeating them', () async {
    final a = await create('a.pdf');
    await recents.add(a);
    await recents.add(await create('b.pdf'));
    await recents.add(a);

    expect(await names(), ['a.pdf', 'b.pdf']);
  });

  test('follows renamed files and forgets missing ones', () async {
    final a = await create('a.pdf');
    await recents.add(a);
    await recents.add(await create('b.pdf'));
    await recents.add(await create('c.pdf'), replacing: a);
    await File(p.join(directory.path, 'b.pdf')).delete();

    expect(await names(), ['c.pdf']);
  });

  test('deletes a PDF', () async {
    final a = await create('a.pdf');
    await recents.add(a);

    await recents.delete(a);

    expect(await names(), isEmpty);
    expect(File(a).existsSync(), isFalse);
  });

  test('lists the images of a folder in page order', () async {
    final folder = await Directory(p.join(directory.path, 'scan')).create();
    for (final page in [10, 2, 1]) {
      await create('scan/image_$page.png');
    }
    await recents.add(folder.path);

    final item = (await recents.load()).single;
    expect(item.files.map(p.basename), [
      'image_1.png',
      'image_2.png',
      'image_10.png',
    ]);

    await recents.delete(folder.path);
    expect(folder.existsSync(), isFalse);
  });
}
