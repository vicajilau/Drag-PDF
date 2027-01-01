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

import 'package:drag_pdf/view_models/pdf_combiner_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('drag_pdf_test'));
  tearDown(() => directory.deleteSync(recursive: true));

  String create(String name, List<int> bytes) =>
      (File('${directory.path}/$name')..writeAsBytesSync(bytes)).path;

  test('only files that can become a PDF are added', () async {
    final pdf = create('document', '%PDF-1.7'.codeUnits);
    final png = create('image.png', [137, 80, 78, 71, 13, 10, 26, 10]);
    final jpg = create('photo.jpg', [255, 216, 255, 224, 0, 16]);
    final fakePdf = create('notes.pdf', 'just text'.codeUnits);
    final empty = create('empty.pdf', []);
    final folder = directory.path;
    final viewModel = PdfCombinerViewModel();

    final rejected = await viewModel.addFiles([
      pdf,
      fakePdf,
      png,
      empty,
      jpg,
      folder,
    ]);

    expect(viewModel.selectedFiles, [pdf, png, jpg]);
    expect(rejected, [fakePdf, empty, folder]);
  });
}
