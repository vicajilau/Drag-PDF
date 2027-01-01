/*
Copyright 2022-2026 Victor Carreras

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

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf_combiner/pdf_combiner.dart';
import 'package:platform_detail/platform_detail.dart';

import '../document_utils/output_paths.dart';
import '../document_utils/supported_files.dart';
import '../models/selected_file.dart';

class PdfCombinerViewModel extends ChangeNotifier {
  final Future<bool> Function(String path) _isSupported;
  final List<SelectedFile> _files = []; // Files to turn into a PDF
  final List<String> _outputFiles = []; // Path for the combined output file
  int _nextId = 0;
  String _outputName = defaultOutputName;

  static const defaultOutputName = 'Drag PDF';

  PdfCombinerViewModel({this._isSupported = isSupportedFile});

  List<SelectedFile> get files => List.unmodifiable(_files);
  List<String> get selectedFiles =>
      List.unmodifiable(_files.map((file) => file.path));
  List<String> get outputFiles => List.unmodifiable(_outputFiles);

  /// Name, without extension, of the PDF that will be created.
  String get outputName => _outputName;

  set outputName(String name) {
    final sanitized = sanitizeFileName(name) ?? defaultOutputName;
    if (sanitized == _outputName) return;
    _outputName = sanitized;
    notifyListeners();
  }

  /// Renames the PDF that has just been created.
  Future<void> renameOutput(String name) async {
    final previous = _outputName;
    outputName = name;
    if (_outputName == previous ||
        _outputFiles.length != 1 ||
        PlatformDetail.isWeb) {
      return;
    }
    final file = File(_outputFiles.first);
    final path = availablePath(file.parent.path, _outputName, '.pdf');
    await file.rename(path);
    _outputFiles.first = path;
    notifyListeners();
  }

  /// Forgets what has been created, keeping the selected files.
  void clearOutputs() {
    _outputFiles.clear();
    notifyListeners();
  }

  /// Allows the user to pick multiple image files and adds them to the selection.
  ///
  /// Returns the paths that were skipped because their type is not supported.
  Future<List<String>> pickImages() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    return prepareFiles(files);
  }

  /// Adds the [files] returned by the file picker that have a local path.
  ///
  /// Returns the paths that were skipped because their type is not supported.
  Future<List<String>> prepareFiles(List<PlatformFile> files) =>
      addFiles(files.map((file) => file.path).nonNulls.toList());

  /// Adds the files dropped by the user.
  ///
  /// Returns the paths that were skipped because their type is not supported.
  Future<List<String>> addFilesDragAndDrop(List<DropItem> files) =>
      addFiles(files.map((file) => file.path).toList());

  /// Adds the files located at [paths] to the selection.
  ///
  /// Returns the paths that were skipped because their type is not supported.
  Future<List<String>> addFiles(List<String> paths) async {
    final supported = <String>[];
    final rejected = <String>[];
    for (final path in paths) {
      (await _isSupported(path) ? supported : rejected).add(path);
    }
    if (supported.isNotEmpty) {
      _files.addAll(
        supported.map((path) => SelectedFile(id: _nextId++, path: path)),
      );
      _outputFiles.clear();
      notifyListeners();
    }
    return rejected;
  }

  /// Checks if the collection is empty.
  ///
  /// This function verifies whether the collection (e.g., list, set, or map) contains any elements.
  /// It returns `true` if the collection is empty, and `false` otherwise.
  ///
  /// @return `true` if the collection is empty, `false` otherwise.
  bool isEmpty() => _files.isEmpty;

  /// Restart the selected files
  void restart() {
    _files.clear();
    _outputFiles.clear();
    _outputName = defaultOutputName;
    notifyListeners();
  }

  /// Combine selected PDF files into a single output file
  Future<String> combinePdfs() async {
    final outputFilePath = await _newPdfPath();

    final result = await PdfCombiner.mergeMultiplePDFs(
      inputs: selectedFiles.map((path) => MergeInput.path(path)).toList(),
      outputPath: outputFilePath,
    ); // Combine the PDFs

    _outputFiles.clear();
    _outputFiles.add(result);
    notifyListeners();
    return result;
  }

  /// Create a PDF file from a list of images
  Future<String> createPDFFromImages() async {
    final outputFilePath = await _newPdfPath();
    final result = await PdfCombiner.createPDFFromMultipleImages(
      inputs: selectedFiles.map((path) => MergeInput.path(path)).toList(),
      outputPath: outputFilePath,
    );

    _outputFiles.clear();
    _outputFiles.add(result);
    notifyListeners();
    return result;
  }

  /// Create a PDF file from a list of documents
  Future<String> createPDFFromDocuments() async {
    final outputFilePath = await _newPdfPath();
    final result = await PdfCombiner.generatePDFFromDocuments(
      inputs: selectedFiles.map((path) => MergeInput.path(path)).toList(),
      outputPath: outputFilePath,
    );

    _outputFiles.clear();
    _outputFiles.add(result);
    notifyListeners();
    return result;
  }

  /// Create a PDF file from a list of images
  Future<List<String>> createImagesFromPDF() async {
    final outputDirPath = await _newImagesDirectory();
    final results = await PdfCombiner.createImagesFromPDF(
      input: MergeInput.path(_files.first.path),
      outputDirPath: outputDirPath,
    );

    _outputFiles.clear();
    _outputFiles.addAll(results);
    notifyListeners();
    return results;
  }

  /// Path for a new PDF that does not overwrite the previous ones.
  Future<String> _newPdfPath() async {
    final directory = await _getOutputDirectory();
    if (directory == null) return '$_outputName.pdf'; // Web
    return availablePath(directory.path, _outputName, '.pdf');
  }

  /// New folder for the images of a PDF, as their names are always the same.
  Future<String> _newImagesDirectory() async {
    final directory = await _getOutputDirectory();
    if (directory == null) return ''; // Web
    final images = Directory(availablePath(directory.path, 'pdf_images'));
    await images.create(recursive: true);
    return images.path;
  }

  /// Get the appropriate directory for saving the output file
  Future<Directory?> _getOutputDirectory() async {
    if (PlatformDetail.isIOS || PlatformDetail.isDesktop) {
      return await getApplicationDocumentsDirectory(); // For iOS & Desktop, return the documents directory
    } else if (PlatformDetail.isAndroid) {
      return await getDownloadsDirectory(); // For Android, return the Downloads directory
    } else if (PlatformDetail.isWeb) {
      return null;
    } else {
      throw UnsupportedError(
        '_getOutputDirectory() in unsupported platform.',
      ); // Throw an error if the platform is unsupported
    }
  }

  /// Removes the selected files
  ///
  /// Returns a function that puts the file back where it was.
  VoidCallback removeFileAt(int index) {
    final file = _files.removeAt(index);
    notifyListeners();
    return () {
      if (_files.contains(file)) return;
      _files.insert(index.clamp(0, _files.length), file);
      _outputFiles.clear();
      notifyListeners();
    };
  }

  /// Reorder the selected files list
  void reorderFiles(int oldIndex, int newIndex) {
    final file = _files.removeAt(oldIndex);
    _files.insert(newIndex, file);
    notifyListeners();
  }

  /// Detects if the selected files are not a single PDF file
  bool isNotSinglePdfLoaded() =>
      _files.length != 1 || !_files.first.path.toLowerCase().endsWith('.pdf');
}
