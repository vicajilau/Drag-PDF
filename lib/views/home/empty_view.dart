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
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:platform_detail/platform_detail.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme.dart';

/// The first screen, with the ways of adding files.
class EmptyView extends StatelessWidget {
  final bool isDragging;
  final VoidCallback? onPickGallery;
  final VoidCallback? onPickFiles;
  final VoidCallback? onScan;

  /// Shown below the ways of adding files.
  final Widget? footer;

  const EmptyView({
    super.key,
    required this.isDragging,
    required this.onPickGallery,
    required this.onPickFiles,
    required this.onScan,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    // With something to show below, the welcome takes less room.
    final isCompact = footer != null;

    final actions = PlatformDetail.isMobile
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              FilledButton.icon(
                onPressed: onScan,
                icon: const Icon(Icons.document_scanner_outlined),
                label: Text(l10n.scan_button),
              ),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: AppTheme.paperButton,
                      onPressed: onPickGallery,
                      icon: const Icon(Icons.image_outlined),
                      label: Text(l10n.photos_button),
                    ),
                  ),
                  Expanded(
                    child: FilledButton.icon(
                      style: AppTheme.paperButton,
                      onPressed: onPickFiles,
                      icon: const Icon(Icons.folder_outlined),
                      label: Text(l10n.files_button),
                    ),
                  ),
                ],
              ),
            ],
          )
        : FilledButton.icon(
            onPressed: onPickFiles,
            icon: const Icon(Icons.folder_outlined),
            label: Text(l10n.add_new_files_tooltip),
          );

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isCompact) ...[
                      AnimatedScale(
                        scale: isDragging ? 1.1 : 1,
                        duration: const Duration(milliseconds: 200),
                        child: const _PaperStack(),
                      ),
                      const SizedBox(height: 32),
                    ],
                    Text(
                      isDragging ? l10n.drop_title : l10n.empty_title,
                      style: isCompact
                          ? theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 26,
                            )
                          : theme.textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      PlatformDetail.isMobile
                          ? l10n.empty_subtitle
                          : l10n.empty_subtitle_desktop,
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: isCompact ? 24 : 40),
                    actions,
                    if (footer != null) ...[
                      const SizedBox(height: 32),
                      footer!,
                    ],
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => launchUrl(_privacyPolicy(l10n)),
                      child: Text(l10n.privacy_policy),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Google Play requires it to be reachable from the app.
  Uri _privacyPolicy(AppLocalizations l10n) {
    final page = l10n.localeName == 'es' ? 'privacy-es' : 'privacy';
    return Uri.parse('https://vicajilau.github.io/Drag-PDF/$page.html');
  }
}

class _PaperStack extends StatelessWidget {
  const _PaperStack();

  Widget _sheet(double dx, double degrees) => Transform.translate(
    offset: Offset(dx, dx == 0 ? -10 : 8),
    child: Transform.rotate(
      angle: degrees * math.pi / 180,
      child: Container(
        width: 112,
        height: 148,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(color: Color(0x40000000), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 9,
          children: [
            for (final width in const [50.0, 84.0, 72.0, 80.0, 40.0])
              Container(width: width, height: 6, color: AppColors.mist),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [_sheet(-42, -12), _sheet(42, 11), _sheet(0, -1)],
      ),
    ),
  );
}
