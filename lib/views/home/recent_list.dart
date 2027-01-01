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
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../core/l10n/app_localizations.dart';
import '../../core/theme.dart';
import '../../document_utils/recent_items.dart';

/// What has been created before, to use it again.
class RecentList extends StatelessWidget {
  final List<RecentItem> recents;
  final ValueChanged<RecentItem> onOpen;
  final ValueChanged<String> onDelete;

  const RecentList({
    super.key,
    required this.recents,
    required this.onOpen,
    required this.onDelete,
  });

  bool _isImages(RecentItem item) => item.files.first != item.path;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(l10n.recent_title, style: Theme.of(context).textTheme.titleMedium),
        for (final recent in recents)
          Material(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              onTap: () => onOpen(recent),
              leading: Icon(
                _isImages(recent)
                    ? Icons.image_outlined
                    : Icons.description_outlined,
                color: AppColors.cobalt,
              ),
              title: Text(
                p.basename(recent.path),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.ink),
              ),
              subtitle: Text(
                [
                  if (_isImages(recent)) l10n.images_count(recent.files.length),
                  dates.formatMediumDate(recent.modified),
                ].join(' · '),
                style: const TextStyle(color: AppColors.inkMuted),
              ),
              trailing: IconButton(
                onPressed: () => onDelete(recent.path),
                tooltip: l10n.delete_file_tooltip(p.basename(recent.path)),
                color: AppColors.inkMuted,
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          ),
      ],
    );
  }
}
