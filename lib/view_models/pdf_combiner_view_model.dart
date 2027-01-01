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
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf_combiner/models/merge_input.dart';
import 'package:pdf_combiner/pdf_combiner.dart';
import 'package:platform_detail/platform_detail.dart';

class PdfCombinerViewModel extends ChangeNotifier {
  final List<String> _selectedFiles =
      []; // List to store selected PDF file paths
  final List<String> _outputFiles = []; // Path for the combined output file

  List<String> get selectedFiles => List.unmodifiable(_selectedFiles);
  List<String> get outputFiles => List.unmodifiable(_outputFiles);

  /// Allows the user to pick multiple image files and adds them to the selection.
  Future<void> pickImages() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    prepareFiles(files);
  }

  /// Adds the [files] returned by the file picker that have a local path.
  ///
  /// Does nothing if [files] is empty, i.e. the user canceled the picker.
  void prepareFiles(List<PlatformFile> files) {
    addFiles(files.map((file) => file.path).nonNulls.toList());
  }

  /// Adds the files located at [paths] to the selection.
  void addFiles(List<String> paths) {
    if (paths.isEmpty) return;
    _selectedFiles.addAll(paths);
    _outputFiles.clear();
    notifyListeners();
  }

  /// drag-and-drop functionality for adding files.
  ///
  /// This function allows users to drag files into the designated area,
  /// automatically adding them to the selected file list for further processing.
  ///
  /// @return Void
  Future<void> addFilesDragAndDrop(List<DropItem> files) async {
    _selectedFiles.addAll(files.map((file) => file.path));
    _outputFiles.clear();
    notifyListeners();
  }

  /// Checks if the collection is empty.
  ///
  /// This function verifies whether the collection (e.g., list, set, or map) contains any elements.
  /// It returns `true` if the collection is empty, and `false` otherwise.
  ///
  /// @return `true` if the collection is empty, `false` otherwise.
  bool isEmpty() => _selectedFiles.isEmpty;

  /// Restart the selected files
  void restart() {
    _selectedFiles.clear();
    _outputFiles.clear();
    notifyListeners();
  }

  /// Combine selected PDF files into a single output file
  Future<String> combinePdfs() async {
    final directory = await _getOutputDirectory();
    String outputFilePath = '${directory?.path}/combined_output.pdf';

    final result = await PdfCombiner.mergeMultiplePDFs(
      inputs: _selectedFiles.map((path) => MergeInput.path(path)).toList(),
      outputPath: outputFilePath,
    ); // Combine the PDFs

    _outputFiles.clear();
    _outputFiles.add(result);
    notifyListeners();
    return result;
  }

  /// Create a PDF file from a list of images
  Future<String> createPDFFromImages() async {
    final directory = await _getOutputDirectory();
    String outputFilePath = '${directory?.path}/combined_output.pdf';
    final result = await PdfCombiner.createPDFFromMultipleImages(
      inputs: _selectedFiles.map((path) => MergeInput.path(path)).toList(),
      outputPath: outputFilePath,
    );

    _outputFiles.clear();
    _outputFiles.add(result);
    notifyListeners();
    return result;
  }

  /// Create a PDF file from a list of documents
  Future<String> createPDFFromDocuments() async {
    final directory = await _getOutputDirectory();
    String outputFilePath = '${directory?.path}/combined_output.pdf';
    final result = await PdfCombiner.generatePDFFromDocuments(
      inputs: _selectedFiles.map((path) => MergeInput.path(path)).toList(),
      outputPath: outputFilePath,
    );

    _outputFiles.clear();
    _outputFiles.add(result);
    notifyListeners();
    return result;
  }

  /// Create a PDF file from a list of images
  Future<List<String>> createImagesFromPDF() async {
    final directory = await _getOutputDirectory();
    final outputFilePath = '${directory?.path}';
    final results = await PdfCombiner.createImageFromPDF(
      input: MergeInput.path(_selectedFiles.first),
      outputDirPath: outputFilePath,
    );

    _outputFiles.clear();
    _outputFiles.addAll(results);
    notifyListeners();
    return results;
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

  /// Copy the output file path to the clipboard
  Future<void> copyOutputToClipboard(int index) async {
    if (_outputFiles.isNotEmpty) {
      await Clipboard.setData(
        ClipboardData(text: _outputFiles[index]),
      ); // Copy output path to clipboard
    }
  }

  /// Copy the selected files' paths to the clipboard
  Future<void> copySelectedFilesToClipboard(int index) async {
    if (_selectedFiles.isNotEmpty) {
      await Clipboard.setData(
        ClipboardData(text: _selectedFiles[index]),
      ); // Copy selected files to clipboard
    }
  }

  /// Removes the selected files
  void removeFileAt(int index) {
    _selectedFiles.removeAt(index);
    notifyListeners();
  }

  /// Reorder the selected files list
  void reorderFiles(int oldIndex, int newIndex) {
    final file = _selectedFiles.removeAt(oldIndex);
    _selectedFiles.insert(newIndex, file);
    notifyListeners();
  }

  /// Detects if the selected files are not a single PDF file
  bool isNotSinglePdfLoaded() =>
      _selectedFiles.length != 1 || !_selectedFiles.first.endsWith('.pdf');
}
