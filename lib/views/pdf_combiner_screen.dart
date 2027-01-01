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
import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:platform_detail/platform_detail.dart';
import 'package:share_plus/share_plus.dart';

import '../core/l10n/app_localizations.dart';
import '../core/theme.dart';
import '../document_utils/shared_files.dart';
import '../document_utils/scan_document.dart';
import '../view_models/pdf_combiner_view_model.dart';
import 'home/empty_view.dart';
import 'home/name_field.dart';
import 'home/page_grid.dart';
import 'home/recent_list.dart';
import 'home/result_view.dart';

class PdfCombinerScreen extends StatefulWidget {
  const PdfCombinerScreen({super.key});

  @override
  State<PdfCombinerScreen> createState() => _PdfCombinerScreenState();
}

class _PdfCombinerScreenState extends State<PdfCombinerScreen> {
  final PdfCombinerViewModel _viewModel = PdfCombinerViewModel();
  final ScanDocument _scanDocument = ScanDocument();
  bool _pickingFiles = false;
  bool _creating = false;
  bool _isDragging = false;

  final ScrollController _gridController = ScrollController();

  /// Files that have arrived while a PDF was being created.
  final List<String> _waiting = [];
  final Map<String, String> _waitingNames = {};

  @override
  void initState() {
    super.initState();
    SharedFiles.listen(_receive);
    _viewModel.loadRecents().catchError((Object e) {
      debugPrint('Could not list the recent items: $e');
    });
  }

  @override
  void dispose() {
    SharedFiles.cancel();
    _gridController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          // The result panel reaches the bottom edge.
          bottom: _viewModel.outputFiles.isEmpty,
          child: DropTarget(
            onDragEntered: (_) => setState(() => _isDragging = true),
            onDragExited: (_) => setState(() => _isDragging = false),
            onDragDone: (details) {
              setState(() => _isDragging = false);
              _addDroppedFiles(details.files);
            },
            child: _body(context),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_creating) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_viewModel.outputFiles.isNotEmpty) {
      return ResultView(
        outputs: _viewModel.outputFiles,
        isImages: _viewModel.outputsAreImages,
        // On web the file has no name of its own.
        name: PlatformDetail.isWeb
            ? _viewModel.outputName
            : p.basenameWithoutExtension(_viewModel.outputFiles.first),
        onBack: () async {
          await _applyName();
          _viewModel.clearOutputs();
        },
        onRestart: () async {
          await _applyName();
          _restart();
        },
        onRename: _rename,
        onOpen: _openOutputFile,
        onSave: _saveOutputFile,
        // Linux cannot share files.
        onShare: PlatformDetail.isLinux ? null : _shareOutputs,
      );
    }
    final onPickFiles = _pickingFiles ? null : _pickAnyFiles;
    if (_viewModel.isEmpty()) {
      return EmptyView(
        isDragging: _isDragging,
        onPickGallery: _pickingFiles ? null : _pickImages,
        onPickFiles: onPickFiles,
        onScan: _pickingFiles ? null : _scan,
        footer: _viewModel.recents.isEmpty
            ? null
            : RecentList(
                recents: _viewModel.recents,
                onOpen: _viewModel.openRecent,
                onDelete: _deleteRecent,
              ),
      );
    }
    return _files(context, onPickFiles);
  }

  Widget _files(BuildContext context, VoidCallback? onPickFiles) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 700;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      l10n.order_title,
                      style: theme.textTheme.headlineMedium,
                    ),
                    Text(
                      PlatformDetail.isMobile
                          ? l10n.order_hint
                          : l10n.order_hint_desktop,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _restart,
                tooltip: l10n.restart_app_tooltip,
                color: Colors.white,
                icon: const Icon(Icons.restart_alt),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageGrid(
            controller: _gridController,
            files: _viewModel.files,
            onReorder: _viewModel.reorderFiles,
            onRemove: _removeFile,
            onOpen: (index) => _open(_viewModel.selectedFiles[index]),
            onAdd: _pickingFiles ? null : _showAddOptions,
          ),
        ),
        isWide ? _wideBar(context) : _bottomBar(context),
      ],
    );
  }

  Widget _createButton(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilledButton(
      onPressed: _createPdf,
      child: Text(l10n.create_pdf_button(_viewModel.selectedFiles.length)),
    );
  }

  Widget? _imagesButton(BuildContext context) {
    if (_viewModel.isNotSinglePdfLoaded()) return null;
    return TextButton.icon(
      onPressed: _createImages,
      icon: const Icon(Icons.image_outlined),
      label: Text(AppLocalizations.of(context).create_images_from_pdf_button),
    );
  }

  Widget _bottomBar(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [_createButton(context), ?_imagesButton(context)],
    ),
  );

  Widget _wideBar(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      spacing: 16,
      children: [
        Expanded(
          child: NameField(
            key: ValueKey(_viewModel.outputName),
            name: _viewModel.outputName,
            onSubmitted: (name) => _viewModel.outputName = name,
          ),
        ),
        if (!_viewModel.isNotSinglePdfLoaded())
          FilledButton.icon(
            style: AppTheme.washButton,
            onPressed: _createImages,
            icon: const Icon(Icons.image_outlined),
            label: Text(
              AppLocalizations.of(context).create_images_from_pdf_button,
            ),
          ),
        Theme(
          data: Theme.of(context).copyWith(
            filledButtonTheme: FilledButtonThemeData(
              style: AppTheme.inkButton.merge(
                FilledButtonTheme.of(context).style,
              ),
            ),
          ),
          child: Builder(builder: _createButton),
        ),
      ],
    ),
  );

  /// Ways of adding more files once there are some.
  Future<void> _showAddOptions() async {
    if (!PlatformDetail.isMobile) return _pickAnyFiles();

    final l10n = AppLocalizations.of(context);
    final pick = await showModalBottomSheet<Future<void> Function()>(
      context: context,
      backgroundColor: AppColors.paper,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (icon, label, action) in [
              (Icons.document_scanner_outlined, l10n.scan_button, _scan),
              (Icons.image_outlined, l10n.photos_button, _pickImages),
              (Icons.folder_outlined, l10n.files_button, _pickAnyFiles),
            ])
              ListTile(
                leading: Icon(icon, color: AppColors.cobalt),
                title: Text(
                  label,
                  style: const TextStyle(color: AppColors.ink),
                ),
                onTap: () => Navigator.pop(context, action),
              ),
          ],
        ),
      ),
    );
    await pick?.call();
  }

  /// Runs [pick] while the buttons that add files are disabled.
  Future<void> _add(Future<List<String>> Function() pick) async {
    setState(() => _pickingFiles = true);
    try {
      _showSkippedFiles(await pick());
    } catch (e) {
      _showSnackbar(e.toString());
    }
    if (mounted) setState(() => _pickingFiles = false);
  }

  Future<void> _pickImages() => _add(_viewModel.pickImages);

  Future<void> _pickAnyFiles() => _add(
    () async =>
        _viewModel.prepareFiles(await FilePicker.pickFiles(type: FileType.any)),
  );

  Future<void> _scan() => _add(() async {
    final paths = await _scanDocument.scanDocumentCamera();
    return paths == null ? [] : _viewModel.addFiles(paths);
  });

  Future<void> _addDroppedFiles(List<DropItem> files) => _receive(
    files.map((file) => file.path).toList(),
    names: {for (final file in files) file.path: file.name},
  );

  /// Adds files that come from outside and tells what has been done with them.
  Future<void> _receive(
    List<String> paths, {
    Map<String, String> names = const {},
  }) async {
    if (_creating) {
      _waiting.addAll(paths);
      _waitingNames.addAll(names);
      return;
    }
    final incoming = await _viewModel.addIncomingFiles(paths, names: names);
    if (!mounted) return;
    if (incoming.added.isEmpty) {
      _showSkippedFiles(incoming.rejected, names);
      return;
    }
    if (!incoming.startedNew) _revealLastFiles();
    if (incoming.rejected.isNotEmpty) {
      _showSkippedFiles(incoming.rejected, names);
    } else if (incoming.previous.isNotEmpty) {
      _announce(incoming, startedNew: incoming.startedNew);
    }
  }

  /// Says how many files have arrived, offering to do the opposite with them.
  void _announce(IncomingFiles incoming, {required bool startedNew}) {
    final l10n = AppLocalizations.of(context);
    final count = incoming.added.length;
    _showSnackbar(
      startedNew
          ? l10n.new_pdf_message(count)
          : l10n.files_added_message(count),
      action: SnackBarAction(
        label: startedNew ? l10n.add_to_previous_button : l10n.new_pdf_button,
        onPressed: () {
          if (startedNew) {
            _viewModel.addToPrevious(incoming);
            _revealLastFiles();
          } else {
            _viewModel.startNewWith(incoming);
          }
          _announce(incoming, startedNew: !startedNew);
        },
      ),
    );
  }

  /// Scrolls to the end of the grid once it shows the new files.
  void _revealLastFiles() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_gridController.hasClients) return;
      _gridController.animateTo(
        _gridController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _showSkippedFiles(
    List<String> paths, [
    Map<String, String> knownNames = const {},
  ]) {
    if (paths.isEmpty || !mounted) return;
    final names = paths
        .map((path) => knownNames[path] ?? p.basename(path))
        .join(', ');
    _showSnackbar(
      AppLocalizations.of(context).unsupported_files_message(names),
    );
  }

  void _removeFile(int index) {
    final name = _viewModel.files[index].name;
    final restore = _viewModel.removeFileAt(index);
    final l10n = AppLocalizations.of(context);
    _showSnackbar(
      l10n.file_removed_message(name),
      action: SnackBarAction(label: l10n.undo_button, onPressed: restore),
    );
  }

  void _restart() => _viewModel.restart();

  Future<void> _deleteRecent(String path) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.delete_pdf_question(p.basename(path))),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.ink),
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: AppTheme.inkButton,
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete_button),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _viewModel.deleteRecent(path);
    } catch (e) {
      _showSnackbar(e.toString());
    }
  }

  Future<void> _create(Future<void> Function() create) async {
    // Let a name being typed lose the focus, so that it is applied.
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    setState(() => _creating = true);
    try {
      await create();
    } catch (e) {
      _showSnackbar(e.toString());
    }
    if (!mounted) return;
    setState(() => _creating = false);
    if (_waiting.isNotEmpty) {
      final paths = List.of(_waiting);
      final names = Map.of(_waitingNames);
      _waiting.clear();
      _waitingNames.clear();
      await _receive(paths, names: names);
    }
  }

  Future<void> _createPdf() => _create(_viewModel.createPDFFromDocuments);

  Future<void> _createImages() => _create(_viewModel.createImagesFromPDF);

  /// The renames asked for, one after another.
  Future<void> _renaming = Future.value();

  Future<void> _rename(String name) => _renaming = _renaming.then((_) async {
    try {
      await _viewModel.renameOutput(name);
    } catch (e) {
      _showSnackbar(e.toString());
    }
  });

  /// Applies a name that is still being typed, as touching a button does not
  /// take the focus from the field.
  Future<void> _applyName() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(Duration.zero);
    await _renaming;
  }

  Future<void> _shareOutputs() async {
    final box = context.findRenderObject() as RenderBox?;
    await _applyName();
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: _viewModel.outputFiles.map(XFile.new).toList(),
          // Required on iPad.
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (e) {
      _showSnackbar(e.toString());
    }
  }

  Future<void> _saveOutputFile(int index) async {
    await _applyName();
    final filePath = _viewModel.outputFiles[index];
    try {
      final outputPath = await FilePicker.saveFile(
        fileName: PlatformDetail.isWeb
            ? _viewModel.outputsAreImages
                  ? '${_viewModel.outputName}_${index + 1}.png'
                  : '${_viewModel.outputName}.pdf'
            : p.basename(filePath),
        bytes: await XFile(filePath).readAsBytes(),
      );
      if (outputPath != null && mounted) {
        _showSnackbar(AppLocalizations.of(context).success_save_file);
      }
    } catch (e) {
      _showSnackbar(e.toString());
    }
  }

  Future<void> _openOutputFile(int index) async {
    await _applyName();
    await _open(_viewModel.outputFiles[index]);
  }

  Future<void> _open(String path) async {
    final result = await OpenFile.open(path);
    if (mounted && result.type != ResultType.done) {
      _showSnackbar(
        AppLocalizations.of(context).failed_open_file(result.message),
      );
    }
  }

  void _showSnackbar(String message, {SnackBarAction? action}) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action: action,
            // A snack bar with an action stays forever by default.
            persist: false,
          ),
        );
    }
  }
}
