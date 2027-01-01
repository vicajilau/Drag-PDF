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
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:platform_detail/platform_detail.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/selected_file.dart';
import 'page_thumbnail.dart';

/// The files that will make the PDF, in order. They can be dragged around.
class PageGrid extends StatelessWidget {
  final List<SelectedFile> files;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(int index) onRemove;
  final void Function(int index) onOpen;
  final VoidCallback? onAdd;

  const PageGrid({
    super.key,
    required this.files,
    required this.onReorder,
    required this.onRemove,
    required this.onOpen,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 0.66,
        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
      ),
      itemCount: files.length + 1,
      itemBuilder: (context, index) => index == files.length
          ? _AddTile(onPressed: onAdd)
          : _tile(context, index),
    );
  }

  Widget _tile(BuildContext context, int index) {
    final file = files[index];
    final tile = _PageTile(
      number: index + 1,
      path: file.path,
      onOpen: () => onOpen(index),
      onRemove: () => onRemove(index),
    );
    final l10n = AppLocalizations.of(context);

    return DragTarget<int>(
      key: ValueKey(file.id),
      onWillAcceptWithDetails: (details) => details.data != file.id,
      onAcceptWithDetails: (details) {
        final from = files.indexWhere((other) => other.id == details.data);
        if (from != -1) onReorder(from, index);
      },
      builder: (context, candidates, _) {
        final child = AnimatedScale(
          scale: candidates.isEmpty ? 1 : 0.92,
          duration: const Duration(milliseconds: 150),
          child: tile,
        );
        final feedback = SizedBox(
          width: 130,
          child: PageThumbnail(path: file.path),
        );
        final placeholder = Opacity(opacity: 0.35, child: tile);

        return Semantics(
          customSemanticsActions: {
            if (index > 0)
              CustomSemanticsAction(label: l10n.move_earlier): () =>
                  onReorder(index, index - 1),
            if (index < files.length - 1)
              CustomSemanticsAction(label: l10n.move_later): () =>
                  onReorder(index, index + 1),
          },
          // A long press on touch screens leaves the swipe to scroll.
          child: PlatformDetail.isMobile
              ? LongPressDraggable<int>(
                  data: file.id,
                  feedback: feedback,
                  childWhenDragging: placeholder,
                  child: child,
                )
              : Draggable<int>(
                  data: file.id,
                  feedback: feedback,
                  childWhenDragging: placeholder,
                  child: child,
                ),
        );
      },
    );
  }
}

class _PageTile extends StatelessWidget {
  final int number;
  final String path;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  const _PageTile({
    required this.number,
    required this.path,
    required this.onOpen,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = p.basename(path);

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                top: 10,
                left: 10,
                right: 10,
                child: Center(
                  child: GestureDetector(
                    onTap: onOpen,
                    child: PageThumbnail(path: path),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.yellow,
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      fontFamily: AppTheme.headingFont,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton.filled(
                  onPressed: onRemove,
                  tooltip: l10n.remove_file_tooltip(name),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, color: Colors.white),
        ),
      ],
    );
  }
}

class _AddTile extends StatelessWidget {
  final VoidCallback? onPressed;

  const _AddTile({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 26),
      child: Center(
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: Tooltip(
            message: AppLocalizations.of(context).add_new_files_tooltip,
            child: OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFAEB7EE), width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Icon(Icons.add, size: 36),
            ),
          ),
        ),
      ),
    );
  }
}
