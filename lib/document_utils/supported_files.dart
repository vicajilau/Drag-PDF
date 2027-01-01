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
import 'package:cross_file/cross_file.dart';
import 'package:file_magic_number/file_magic_number.dart';

/// Whether the file at [path] can be turned into a PDF, that is, whether it is
/// a PDF, PNG, JPEG or HEIC file.
///
/// Only the header is read, so the size of the file does not matter. Returns
/// `false` for folders and files that cannot be read.
Future<bool> isSupportedFile(String path) async {
  try {
    final header = await XFile(path).openRead(0, 512).first;
    return const {
      FileMagicNumberType.pdf,
      FileMagicNumberType.png,
      FileMagicNumberType.jpg,
      FileMagicNumberType.heic,
    }.contains(FileMagicNumber.detectFileTypeFromBytes(header));
  } catch (_) {
    return false;
  }
}
