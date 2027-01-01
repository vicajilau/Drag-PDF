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
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme.dart';

/// Name of the PDF. It is applied on submit and when the field loses focus.
class NameField extends StatefulWidget {
  final String name;
  final ValueChanged<String> onSubmitted;

  const NameField({super.key, required this.name, required this.onSubmitted});

  @override
  State<NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<NameField> {
  late final _controller = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFD9DCEF), width: 2),
    );

    return Focus(
      onFocusChange: (focused) {
        if (!focused) widget.onSubmitted(_controller.text);
      },
      child: TextField(
        controller: _controller,
        onSubmitted: widget.onSubmitted,
        textInputAction: TextInputAction.done,
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        style: const TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
        cursorColor: AppColors.cobalt,
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context).file_name_label,
          labelStyle: const TextStyle(color: AppColors.inkMuted),
          floatingLabelStyle: const TextStyle(color: AppColors.inkMuted),
          filled: true,
          fillColor: AppColors.paper,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: AppColors.cobalt, width: 2),
          ),
          isDense: true,
        ),
      ),
    );
  }
}
