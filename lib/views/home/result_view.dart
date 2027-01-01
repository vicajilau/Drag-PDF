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
import 'package:cross_file/cross_file.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/extensions/file_size_extension.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme.dart';
import 'name_field.dart';
import 'page_thumbnail.dart';

/// What has been created, and what can be done with it.
class ResultView extends StatelessWidget {
  final List<String> outputs;

  /// Whether the outputs are images and not a PDF.
  final bool isImages;

  /// Name of the PDF, without extension.
  final String name;
  final VoidCallback onBack;
  final VoidCallback onRestart;
  final ValueChanged<String> onRename;
  final void Function(int index) onOpen;
  final void Function(int index) onSave;

  /// `null` where the platform cannot share files.
  final VoidCallback? onShare;

  const ResultView({
    super.key,
    required this.outputs,
    required this.isImages,
    required this.name,
    required this.onBack,
    required this.onRestart,
    required this.onRename,
    required this.onOpen,
    required this.onSave,
    required this.onShare,
  });

  bool get _isSinglePdf => !isImages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              IconButton.filled(
                onPressed: onBack,
                tooltip: l10n.back_button,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.paper,
                  foregroundColor: AppColors.ink,
                ),
                icon: const Icon(Icons.arrow_back),
              ),
              const Spacer(),
              TextButton(onPressed: onRestart, child: Text(l10n.new_button)),
            ],
          ),
        ),
        Text(l10n.done_title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 16),
        Expanded(child: _isSinglePdf ? _single(context) : _images(context)),
        _panel(context),
      ],
    );
  }

  Widget _single(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
    child: Column(
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: GestureDetector(
              onTap: () => onOpen(0),
              child: PageThumbnail(path: outputs.first),
            ),
          ),
        ),
        const SizedBox(height: 10),
        FutureBuilder<int>(
          key: ValueKey(outputs.first),
          future: XFile(outputs.first).length(),
          builder: (context, snapshot) =>
              Text(snapshot.data?.asFileSize() ?? ''),
        ),
      ],
    ),
  );

  Widget _images(BuildContext context) => GridView.builder(
    padding: const EdgeInsets.all(20),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 200,
      childAspectRatio: 0.62,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
    ),
    itemCount: outputs.length,
    itemBuilder: (context, index) => Column(
      children: [
        Expanded(
          child: Center(
            child: GestureDetector(
              onTap: () => onOpen(index),
              child: PageThumbnail(path: outputs[index]),
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () => onSave(index),
          icon: const Icon(Icons.save_alt, size: 18),
          label: Text(AppLocalizations.of(context).save_button),
        ),
      ],
    ),
  );

  Widget _panel(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                if (_isSinglePdf)
                  NameField(
                    key: ValueKey(outputs.first),
                    name: name,
                    onSubmitted: onRename,
                  ),
                if (onShare != null)
                  FilledButton.icon(
                    style: AppTheme.inkButton,
                    onPressed: onShare,
                    icon: const Icon(Icons.ios_share),
                    label: Text(l10n.share_button),
                  ),
                if (_isSinglePdf)
                  Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: AppTheme.washButton,
                          onPressed: () => onSave(0),
                          icon: const Icon(Icons.save_alt),
                          label: Text(l10n.save_button),
                        ),
                      ),
                      Expanded(
                        child: FilledButton.icon(
                          style: AppTheme.washButton,
                          onPressed: () => onOpen(0),
                          icon: const Icon(Icons.visibility_outlined),
                          label: Text(l10n.open_button),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
