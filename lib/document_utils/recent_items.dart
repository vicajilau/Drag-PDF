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
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Something created before: a PDF, or the folder with the images of one.
///
/// Its [files] are the PDF itself, or the images in order.
typedef RecentItem = ({String path, DateTime modified, List<String> files});

/// Remembers what has been created, the newest first.
///
/// Only their names are kept, as on iOS the path of the folder of the app
/// changes when it is updated.
class RecentItems {
  /// The folder where the PDFs are created, or null if they are not kept.
  final Future<Directory?> Function() pdfDirectory;

  /// The folder for the list itself.
  final Future<Directory> Function() indexDirectory;

  static const _limit = 20;

  const RecentItems({required this.pdfDirectory, required this.indexDirectory});

  /// The items of the list that still exist.
  Future<List<RecentItem>> load() async {
    final directory = await pdfDirectory();
    if (directory == null) return [];
    final recents = <RecentItem>[];
    for (final name in await _names()) {
      final path = p.join(directory.path, name);
      final stat = await FileStat.stat(path);
      final files = switch (stat.type) {
        FileSystemEntityType.file => [path],
        FileSystemEntityType.directory => await _images(path),
        _ => <String>[],
      };
      if (files.isNotEmpty) {
        recents.add((path: path, modified: stat.modified, files: files));
      }
    }
    return recents;
  }

  /// Puts the file or folder at [path] first, taking the place of [replacing].
  Future<void> add(String path, {String? replacing}) async {
    if (await pdfDirectory() == null) return;
    final names = await _names()
      ..remove(p.basename(path))
      ..remove(replacing == null ? null : p.basename(replacing));
    await _write([p.basename(path), ...names].take(_limit).toList());
  }

  /// Deletes the file or folder at [path].
  Future<void> delete(String path) async {
    if (await FileSystemEntity.isDirectory(path)) {
      await Directory(path).delete(recursive: true);
    } else if (await File(path).exists()) {
      await File(path).delete();
    }
    await _write(
      await _names()
        ..remove(p.basename(path)),
    );
  }

  /// The images of [directory], with page 2 before page 10.
  Future<List<String>> _images(String directory) async {
    final images = [
      await for (final entry in Directory(directory).list())
        if (entry is File &&
            const ['.png', '.jpg'].contains(p.extension(entry.path)))
          entry.path,
    ];
    return images..sort(
      (a, b) =>
          a.length != b.length ? a.length.compareTo(b.length) : a.compareTo(b),
    );
  }

  Future<File> _index() async =>
      File(p.join((await indexDirectory()).path, 'recent_pdfs.json'));

  Future<List<String>> _names() async {
    final index = await _index();
    if (!await index.exists()) return [];
    try {
      final names = jsonDecode(await index.readAsString());
      return names is List ? names.whereType<String>().toList() : [];
    } on FormatException {
      return [];
    }
  }

  Future<void> _write(List<String> names) async {
    final index = await _index();
    await index.parent.create(recursive: true);
    await index.writeAsString(jsonEncode(names));
  }
}
