import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:drag_pdf/view_models/pdf_combiner_view_model.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakePlatformFile extends PlatformFile {
  _FakePlatformFile(this.path);

  @override
  final String path;

  @override
  String get name => path.split('/').last;

  @override
  Uri get uri => Uri.file(path);

  @override
  XFile get xFile => XFile(path);

  @override
  int? lengthSync() => null;

  @override
  Future<int?> length() async => null;

  @override
  Future<Uint8List> readAsBytes() async => Uint8List(0);

  @override
  Stream<Uint8List> readAsByteStream() => const Stream.empty();
}

void main() {
  group('PdfCombinerViewModel Tests', () {
    late PdfCombinerViewModel viewModel;

    setUp(() {
      viewModel = PdfCombinerViewModel(isSupported: (_) async => true);
    });

    test('Initial state should be empty', () {
      expect(viewModel.selectedFiles, isEmpty);
      expect(viewModel.outputFiles, isEmpty);
      expect(viewModel.isEmpty(), isTrue);
      expect(viewModel.isNotSinglePdfLoaded(), isTrue);
    });

    test(
      'prepareFiles should add files to selectedFiles and notify listeners',
      () async {
        bool notified = false;
        viewModel.addListener(() {
          notified = true;
        });

        final file1 = _FakePlatformFile('path/to/file1.pdf');
        final file2 = _FakePlatformFile('path/to/file2.png');
        final result = [file1, file2];

        await viewModel.prepareFiles(result);

        expect(viewModel.selectedFiles.length, 2);
        expect(viewModel.selectedFiles[0], 'path/to/file1.pdf');
        expect(viewModel.selectedFiles[1], 'path/to/file2.png');
        expect(viewModel.isEmpty(), isFalse);
        expect(notified, isTrue);
      },
    );

    test('incoming files join the ones being edited', () async {
      await viewModel.addFiles(['a.pdf']);

      final incoming = await viewModel.addIncomingFiles(['b.pdf']);

      expect(viewModel.selectedFiles, ['a.pdf', 'b.pdf']);
      viewModel.startNewWith(incoming);
      expect(viewModel.selectedFiles, ['b.pdf']);
      viewModel.addToPrevious(incoming);
      expect(viewModel.selectedFiles, ['a.pdf', 'b.pdf']);
    });

    test('keeps the name of files whose path does not have one', () async {
      await viewModel.addFiles(
        ['blob:http://localhost/1234'],
        names: {'blob:http://localhost/1234': 'invoice.pdf'},
      );

      expect(viewModel.files.single.name, 'invoice.pdf');
      expect(viewModel.isNotSinglePdfLoaded(), isFalse);
    });

    test('a removed file can be put back where it was', () async {
      await viewModel.addFiles(['a.pdf', 'b.pdf', 'c.pdf']);

      final restore = viewModel.removeFileAt(1);
      restore();
      restore();

      expect(viewModel.selectedFiles, ['a.pdf', 'b.pdf', 'c.pdf']);
    });

    test('removeFileAt should remove file and notify listeners', () async {
      final file1 = _FakePlatformFile('path/to/file1.pdf');
      final file2 = _FakePlatformFile('path/to/file2.png');
      final result = [file1, file2];
      await viewModel.prepareFiles(result);

      bool notified = false;
      viewModel.addListener(() {
        notified = true;
      });

      viewModel.removeFileAt(0);

      expect(viewModel.selectedFiles.length, 1);
      expect(viewModel.selectedFiles[0], 'path/to/file2.png');
      expect(notified, isTrue);
    });

    test(
      'reorderFiles should correctly reorder and notify listeners',
      () async {
        final file1 = _FakePlatformFile('path/to/file1.pdf');
        final file2 = _FakePlatformFile('path/to/file2.png');
        final result = [file1, file2];
        await viewModel.prepareFiles(result);

        bool notified = false;
        viewModel.addListener(() {
          notified = true;
        });

        viewModel.reorderFiles(0, 1);

        expect(viewModel.selectedFiles[0], 'path/to/file2.png');
        expect(viewModel.selectedFiles[1], 'path/to/file1.pdf');
        expect(notified, isTrue);
      },
    );

    test(
      'restart should clear selectedFiles and outputFiles and notify listeners',
      () async {
        final file1 = _FakePlatformFile('path/to/file1.pdf');
        final result = [file1];
        await viewModel.prepareFiles(result);

        bool notified = false;
        viewModel.addListener(() {
          notified = true;
        });

        viewModel.restart();

        expect(viewModel.selectedFiles, isEmpty);
        expect(viewModel.outputFiles, isEmpty);
        expect(notified, isTrue);
      },
    );

    test('isNotSinglePdfLoaded checks correct conditions', () async {
      // Empty: should return true
      expect(viewModel.isNotSinglePdfLoaded(), isTrue);

      // One non-pdf: should return true
      final fileImage = _FakePlatformFile('path/to/file.png');
      await viewModel.prepareFiles([fileImage]);
      expect(viewModel.isNotSinglePdfLoaded(), isTrue);

      // One pdf: should return false
      viewModel.restart();
      final filePdf = _FakePlatformFile('path/to/file.pdf');
      await viewModel.prepareFiles([filePdf]);
      expect(viewModel.isNotSinglePdfLoaded(), isFalse);

      // Multiple files including pdf: should return true
      await viewModel.prepareFiles([fileImage]);
      expect(viewModel.isNotSinglePdfLoaded(), isTrue);
    });

    test('the same file added twice gets two different entries', () async {
      await viewModel.addFiles(['a.pdf', 'a.pdf']);
      expect(viewModel.selectedFiles, ['a.pdf', 'a.pdf']);
      expect(viewModel.files.map((file) => file.id).toSet(), hasLength(2));

      final remaining = viewModel.files.last.id;
      viewModel.removeFileAt(0);
      expect(viewModel.files.single.id, remaining);
    });

    test(
      'a single PDF is detected whatever the case of its extension',
      () async {
        await viewModel.addFiles(['SCAN.PDF']);
        expect(viewModel.isNotSinglePdfLoaded(), isFalse);
      },
    );
  });
}
