/*
Copyright 2022-2025 Victor Carreras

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
import 'package:material_ui/material_ui.dart';
import 'package:pdf_combiner/pdf_combiner.dart';

import 'pdf_preview.dart';

final _cache = <String, Future<ImageProvider>>{};

/// Renders the first page of the PDF at [path], a blob URL that never changes.
Future<ImageProvider> firstPage(String path) =>
    _cache[path] ??= _render(path).onError((Object error, stack) {
      _cache.remove(path);
      Error.throwWithStackTrace(error, stack);
    });

Future<ImageProvider> _render(String path) async {
  final images = await PdfCombiner.createImagesFromPDF(
    input: MergeInput.path(path),
    outputDirPath: '',
    config: thumbnailConfig,
  );
  return NetworkImage(images.first);
}
