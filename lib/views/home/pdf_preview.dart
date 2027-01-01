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

import '../../core/theme.dart';
import 'first_page_io.dart' if (dart.library.js_interop) 'first_page_web.dart';

/// The first page of the PDF located at [path].
class PdfPreview extends StatefulWidget {
  final String path;

  const PdfPreview({super.key, required this.path});

  @override
  State<PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends State<PdfPreview> {
  late Future<ImageProvider> _page = firstPage(widget.path);

  @override
  void didUpdateWidget(PdfPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _page = firstPage(widget.path);
  }

  static const _fallback = Center(
    child: Icon(Icons.description_outlined, size: 40, color: AppColors.cobalt),
  );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _page,
      builder: (context, snapshot) {
        final image = snapshot.data;
        if (image == null) return _fallback;
        return Image(
          image: image,
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => _fallback,
        );
      },
    );
  }
}

/// Configuration to render only what a thumbnail shows.
const thumbnailConfig = ImageFromPdfConfig(
  rescale: ImageScale(width: 400, height: 0),
  maxPages: 1,
);
