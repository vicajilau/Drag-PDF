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

import 'package:drag_pdf/document_utils/output_paths.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('drag_pdf_test'));
  tearDown(() => directory.deleteSync(recursive: true));

  String next() => availablePath(directory.path, 'combined_output', '.pdf');

  test('existing files are never overwritten', () {
    expect(p.basename(next()), 'combined_output.pdf');
    File(next()).createSync();
    expect(p.basename(next()), 'combined_output (1).pdf');
    File(next()).createSync();
    expect(p.basename(next()), 'combined_output (2).pdf');
  });

  group('sanitizeFileName', () {
    test('removes what a file name cannot have', () {
      expect(sanitizeFileName('  ../My: report?.PDF '), 'My report');
      expect(sanitizeFileName('a' * 100), hasLength(80));
    });

    test('returns null when nothing is left', () {
      expect(sanitizeFileName(' /.pdf'), isNull);
    });
  });
}
