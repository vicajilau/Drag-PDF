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
import 'package:drag_pdf/core/l10n/app_localizations.dart';
import 'package:drag_pdf/view_models/pdf_combiner_view_model.dart';
import 'package:drag_pdf/views/components/desktop/desktop_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the same file can be listed twice and removed', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final viewModel = PdfCombinerViewModel(isSupported: (_) async => true);
    await viewModel.addFiles(['a.pdf', 'a.pdf']);
    void ignore(int _) {}

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) => DesktopLayout(
              viewModel: viewModel,
              isDragging: false,
              pickingFiles: false,
              onPickFiles: () {},
              onRestart: () {},
              onOpenInput: ignore,
              onRemoveInput: viewModel.removeFileAt,
              onReorder: viewModel.reorderFiles,
              onOpenOutput: ignore,
              onCopyOutput: ignore,
              onSaveOutput: ignore,
              onCreatePdf: () {},
              onCreateImages: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('a.pdf'), findsNWidgets(2));

    viewModel.removeFileAt(0);
    await tester.pump();

    expect(find.text('a.pdf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
