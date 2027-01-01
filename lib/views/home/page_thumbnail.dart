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
import 'package:path/path.dart' as p;

import '../../core/theme.dart';
import 'file_image_io.dart' if (dart.library.js_interop) 'file_image_web.dart';
import 'pdf_preview.dart';

/// A sheet of paper showing the first page of a PDF, or an image.
class PageThumbnail extends StatelessWidget {
  final String path;

  /// Builds the preview of a file. It can be replaced in tests.
  static Widget Function(String path) preview = _preview;

  const PageThumbnail({super.key, required this.path});

  static Widget _preview(String path) {
    final isPdf = p.extension(path).toLowerCase() == '.pdf';
    if (isPdf) return PdfPreview(path: path);

    return Image(
      image: ResizeImage(fileImage(path), width: 500),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      // Web blobs and extensionless PDFs end up here.
      errorBuilder: (_, _, _) => PdfPreview(path: path),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ExcludeSemantics(child: preview(path)),
      ),
    );
  }
}
