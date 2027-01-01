// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get restart_app_tooltip => 'Start over';

  @override
  String get add_new_files_tooltip => 'Add files';

  @override
  String get order_title => 'Order the pages';

  @override
  String get order_hint => 'Press and hold one to move it';

  @override
  String get order_hint_desktop => 'Drag them to move them';

  @override
  String get empty_title => 'Put your papers together in a PDF';

  @override
  String get empty_subtitle => 'Photos, scans and PDFs, in the order you want.';

  @override
  String get empty_subtitle_desktop =>
      'Drop PDFs and images here, in the order you want.';

  @override
  String get drop_title => 'Drop them here';

  @override
  String get scan_button => 'Scan document';

  @override
  String get photos_button => 'Photos';

  @override
  String get files_button => 'Files';

  @override
  String create_pdf_button(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create PDF with $count files',
      one: 'Create PDF with 1 file',
    );
    return '$_temp0';
  }

  @override
  String get create_images_from_pdf_button => 'Turn into images';

  @override
  String get done_title => 'Done!';

  @override
  String get file_name_label => 'File name';

  @override
  String get share_button => 'Share';

  @override
  String get save_button => 'Save';

  @override
  String get open_button => 'Open';

  @override
  String get back_button => 'Back';

  @override
  String get new_button => 'New';

  @override
  String remove_file_tooltip(String name) {
    return 'Remove $name';
  }

  @override
  String get move_earlier => 'Move earlier';

  @override
  String get move_later => 'Move later';

  @override
  String get undo_button => 'Undo';

  @override
  String files_added_message(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files added',
      one: '1 file added',
    );
    return '$_temp0';
  }

  @override
  String new_pdf_message(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New PDF with $count files',
      one: 'New PDF with 1 file',
    );
    return '$_temp0';
  }

  @override
  String get new_pdf_button => 'New PDF';

  @override
  String get add_to_previous_button => 'Add to previous';

  @override
  String get recent_title => 'Recent';

  @override
  String images_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String delete_file_tooltip(String name) {
    return 'Delete $name';
  }

  @override
  String delete_pdf_question(String name) {
    return 'Delete $name? This cannot be undone.';
  }

  @override
  String get delete_button => 'Delete';

  @override
  String get privacy_policy => 'Privacy policy';

  @override
  String file_removed_message(Object path) {
    return 'File ($path) removed.';
  }

  @override
  String failed_open_file(Object error) {
    return 'Failed to open file. Error: ($error).';
  }

  @override
  String get success_save_file => 'File saved successfully!';

  @override
  String unsupported_files_message(String names) {
    return 'Unsupported files were skipped: ($names). Only PDF, PNG, JPG and HEIC can be added.';
  }
}
