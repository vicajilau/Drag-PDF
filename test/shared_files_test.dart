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
import 'package:drag_pdf/document_utils/shared_files.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  test('takes the shared files on start and when more arrive', () async {
    var pending = ['a.pdf'];
    messenger.setMockMethodCallHandler(SharedFiles.channel, (call) async {
      final files = pending;
      pending = [];
      return files;
    });
    addTearDown(() {
      SharedFiles.cancel();
      messenger.setMockMethodCallHandler(SharedFiles.channel, null);
    });
    final received = <List<String>>[];

    await SharedFiles.listen(received.add);
    pending = ['b.png'];
    await messenger.handlePlatformMessage(
      SharedFiles.channel.name,
      SharedFiles.channel.codec.encodeMethodCall(
        const MethodCall('filesShared'),
      ),
      (_) {},
    );
    await pumpEventQueue();

    expect(received, [
      ['a.pdf'],
      ['b.png'],
    ]);
  });
}
