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
import 'package:flutter/services.dart';

/// The files that other apps share with this one. Only Android sends them.
abstract final class SharedFiles {
  static const channel = MethodChannel(
    'es.victorcarreras.drag_pdf/shared_files',
  );

  /// Calls [onFiles] with the files shared to open the app, and with the ones
  /// shared while it is running.
  static Future<void> listen(void Function(List<String> paths) onFiles) {
    Future<void> take() async {
      try {
        final paths = await channel.invokeListMethod<String>('takeSharedFiles');
        if (paths != null && paths.isNotEmpty) onFiles(paths);
      } on MissingPluginException {
        // The platform cannot receive files.
      }
    }

    channel.setMethodCallHandler((call) async {
      if (call.method == 'filesShared') await take();
    });
    return take();
  }

  static void cancel() => channel.setMethodCallHandler(null);
}
