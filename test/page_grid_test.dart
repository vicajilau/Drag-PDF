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
import 'package:drag_pdf/views/home/page_grid.dart';
import 'package:drag_pdf/views/home/page_thumbnail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late PdfCombinerViewModel viewModel;

  setUp(() {
    // Rendering a PDF needs the native code.
    final preview = PageThumbnail.preview;
    addTearDown(() => PageThumbnail.preview = preview);
    PageThumbnail.preview = (_) => const SizedBox.expand();
    viewModel = PdfCombinerViewModel(isSupported: (_) async => true);
  });

  Future<void> pumpGrid(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) => PageGrid(
            files: viewModel.files,
            onReorder: viewModel.reorderFiles,
            onRemove: viewModel.removeFileAt,
            onOpen: (_) {},
            onAdd: () {},
          ),
        ),
      ),
    ),
  );

  testWidgets('the same file can be listed twice and removed', (tester) async {
    await viewModel.addFiles(['a.pdf', 'a.pdf']);
    await pumpGrid(tester);
    expect(find.text('a.pdf'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Remove a.pdf').first);
    await tester.pump();

    expect(find.text('a.pdf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dragging a page onto another one moves it', (tester) async {
    await viewModel.addFiles(['a.pdf', 'b.pdf']);
    await pumpGrid(tester);

    final from = tester.getCenter(find.byType(PageThumbnail).first);
    final to = tester.getCenter(find.byType(PageThumbnail).last);
    final gesture = await tester.startGesture(from);
    // Tests run as Android, where a long press starts the drag.
    await tester.pump(const Duration(seconds: 1));
    await gesture.moveTo(to);
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(viewModel.selectedFiles, ['b.pdf', 'a.pdf']);
  });

  testWidgets('a page can be dragged further than what is visible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await viewModel.addFiles([for (var i = 0; i < 30; i++) '$i.pdf']);
    await pumpGrid(tester);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PageThumbnail).first),
    );
    await tester.pump(const Duration(seconds: 1));
    // Held close to the bottom edge, without moving.
    await gesture.moveTo(const Offset(100, 590));
    for (var i = 0; i < 600; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('29.pdf'), findsOneWidget);

    await gesture.moveTo(tester.getCenter(find.text('29.pdf')));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(viewModel.selectedFiles.last, '0.pdf');
    expect(tester.takeException(), isNull);
  });
}
