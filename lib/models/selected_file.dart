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
import 'package:path/path.dart' as p;

/// A file in the input list.
class SelectedFile {
  /// Identifies this entry, so the same file can be added more than once.
  final int id;
  final String path;

  /// Name to show. On web it cannot be taken from the path, a `blob:` URL.
  final String name;

  SelectedFile({required this.id, required this.path, String? name})
    : name = name ?? p.basename(path);
}
