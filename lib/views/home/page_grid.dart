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
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:platform_detail/platform_detail.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme.dart';
import '../../models/selected_file.dart';
import 'page_thumbnail.dart';

/// The files that will make the PDF, in order. They can be dragged around.
class PageGrid extends StatefulWidget {
  final List<SelectedFile> files;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(int index) onRemove;
  final void Function(int index) onOpen;
  final VoidCallback? onAdd;
  final ScrollController? controller;

  const PageGrid({
    super.key,
    required this.files,
    required this.onReorder,
    required this.onRemove,
    required this.onOpen,
    required this.onAdd,
    this.controller,
  });

  @override
  State<PageGrid> createState() => _PageGridState();
}

class _PageGridState extends State<PageGrid> {
  /// How close to an edge, in pixels, a dragged page starts to scroll the grid.
  static const _scrollMargin = 80.0;

  // The drag is followed here, and not by the dragged tile, as the tile is
  // disposed once the grid has scrolled far enough.
  int? _pointer;
  int? _draggedId;
  Offset? _position;
  EdgeDraggingAutoScroller? _scroller;

  List<SelectedFile> get files => widget.files;

  void _startDrag(BuildContext context, int id) {
    _draggedId = id;
    _scroller = EdgeDraggingAutoScroller(
      Scrollable.of(context),
      // Each step only reaches the finger, so the next one has to be asked for.
      onScrollViewScrolled: _scrollIfNeeded,
      velocityScalar: 20,
    );
  }

  void _follow(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    _position = event.position;
    _scrollIfNeeded();
  }

  void _scrollIfNeeded() {
    final position = _position;
    if (position == null) return;
    _scroller?.startAutoScrollIfNecessary(
      Rect.fromCircle(center: position, radius: _scrollMargin),
    );
  }

  /// Moves the dragged page to the place it has been released on.
  ///
  /// The place is looked up now because a [DragTarget] only notices what is
  /// under the finger when it moves, not when the grid scrolls below it.
  void _endDrag(PointerEvent event) {
    if (event.pointer != _pointer) return;
    final id = _draggedId;
    _stopDrag();
    if (id == null || event is! PointerUpEvent) return;

    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      event.position,
      View.of(context).viewId,
    );
    for (final entry in result.path) {
      final target = entry.target;
      if (target is! RenderMetaData) continue;
      final slot = target.metaData;
      if (slot is! _Slot) continue;
      final from = files.indexWhere((file) => file.id == id);
      final to = files.indexWhere((file) => file.id == slot.id);
      if (from != -1 && to != -1 && from != to) widget.onReorder(from, to);
      return;
    }
  }

  void _stopDrag() {
    _scroller?.stopAutoScroll();
    _scroller = null;
    _draggedId = null;
    _pointer = null;
    _position = null;
  }

  @override
  void dispose() {
    _stopDrag();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        if (_draggedId == null) _pointer = event.pointer;
      },
      onPointerMove: _follow,
      onPointerUp: _endDrag,
      onPointerCancel: _endDrag,
      child: _grid(context),
    );
  }

  Widget _grid(BuildContext context) {
    return GridView.builder(
      controller: widget.controller,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 0.66,
        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
      ),
      itemCount: files.length + 1,
      itemBuilder: (context, index) => index == files.length
          ? _AddTile(onPressed: widget.onAdd)
          : _tile(context, index),
    );
  }

  Widget _tile(BuildContext context, int index) {
    final file = files[index];
    final tile = _PageTile(
      number: index + 1,
      path: file.path,
      onOpen: () => widget.onOpen(index),
      onRemove: () => widget.onRemove(index),
    );
    final l10n = AppLocalizations.of(context);

    return DragTarget<int>(
      key: ValueKey(file.id),
      onWillAcceptWithDetails: (details) => details.data != file.id,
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

        void started() => _startDrag(context, file.id);

        final semantics = Semantics(
          customSemanticsActions: {
            if (index > 0)
              CustomSemanticsAction(label: l10n.move_earlier): () =>
                  widget.onReorder(index, index - 1),
            if (index < files.length - 1)
              CustomSemanticsAction(label: l10n.move_later): () =>
                  widget.onReorder(index, index + 1),
          },
          // A long press on touch screens leaves the swipe to scroll.
          child: PlatformDetail.isMobile
              ? LongPressDraggable<int>(
                  data: file.id,
                  onDragStarted: started,
                  feedback: feedback,
                  childWhenDragging: placeholder,
                  child: child,
                )
              : Draggable<int>(
                  data: file.id,
                  onDragStarted: started,
                  feedback: feedback,
                  childWhenDragging: placeholder,
                  child: child,
                ),
        );

        return MetaData(
          metaData: _Slot(file.id),
          behavior: HitTestBehavior.opaque,
          child: semantics,
        );
      },
    );
  }
}

/// Marks the place of the file with [id], to find it under the finger.
class _Slot {
  final int id;

  const _Slot(this.id);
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
