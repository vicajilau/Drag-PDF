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

import 'package:path/path.dart' as p;

/// Returns a path inside [directory] that is not taken yet, adding a number to
/// [name] if needed: `name.pdf`, `name (1).pdf`, `name (2).pdf`...
String availablePath(String directory, String name, [String extension = '']) {
  var path = p.join(directory, '$name$extension');
  for (var i = 1; _exists(path); i++) {
    path = p.join(directory, '$name ($i)$extension');
  }
  return path;
}

bool _exists(String path) =>
    FileSystemEntity.typeSync(path) != FileSystemEntityType.notFound;

/// [name] without the characters that file systems reject and without a
/// `.pdf` extension, or `null` if nothing is left.
String? sanitizeFileName(String name) {
  final clean = name
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '')
      .replaceFirst(RegExp(r'\.pdf\s*$', caseSensitive: false), '')
      .replaceFirst(RegExp(r'^[.\s]+'), '')
      .trim();
  if (clean.isEmpty) return null;
  // Most file systems limit names to 255 bytes.
  return clean.length > 80 ? clean.substring(0, 80).trim() : clean;
}
