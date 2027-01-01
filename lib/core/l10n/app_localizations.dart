import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @restart_app_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get restart_app_tooltip;

  /// No description provided for @add_new_files_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get add_new_files_tooltip;

  /// No description provided for @order_title.
  ///
  /// In en, this message translates to:
  /// **'Order the pages'**
  String get order_title;

  /// No description provided for @order_hint.
  ///
  /// In en, this message translates to:
  /// **'Press and hold one to move it'**
  String get order_hint;

  /// No description provided for @order_hint_desktop.
  ///
  /// In en, this message translates to:
  /// **'Drag them to move them'**
  String get order_hint_desktop;

  /// No description provided for @empty_title.
  ///
  /// In en, this message translates to:
  /// **'Put your papers together in a PDF'**
  String get empty_title;

  /// No description provided for @empty_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Photos, scans and PDFs, in the order you want.'**
  String get empty_subtitle;

  /// No description provided for @empty_subtitle_desktop.
  ///
  /// In en, this message translates to:
  /// **'Drop PDFs and images here, in the order you want.'**
  String get empty_subtitle_desktop;

  /// No description provided for @drop_title.
  ///
  /// In en, this message translates to:
  /// **'Drop them here'**
  String get drop_title;

  /// No description provided for @scan_button.
  ///
  /// In en, this message translates to:
  /// **'Scan document'**
  String get scan_button;

  /// No description provided for @photos_button.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos_button;

  /// No description provided for @files_button.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files_button;

  /// No description provided for @create_pdf_button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Create PDF with 1 file} other{Create PDF with {count} files}}'**
  String create_pdf_button(int count);

  /// No description provided for @create_images_from_pdf_button.
  ///
  /// In en, this message translates to:
  /// **'Turn into images'**
  String get create_images_from_pdf_button;

  /// No description provided for @done_title.
  ///
  /// In en, this message translates to:
  /// **'Done!'**
  String get done_title;

  /// No description provided for @file_name_label.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get file_name_label;

  /// No description provided for @share_button.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share_button;

  /// No description provided for @save_button.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save_button;

  /// No description provided for @open_button.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open_button;

  /// No description provided for @back_button.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back_button;

  /// No description provided for @new_button.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get new_button;

  /// No description provided for @remove_file_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String remove_file_tooltip(String name);

  /// No description provided for @move_earlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get move_earlier;

  /// No description provided for @move_later.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get move_later;

  /// No description provided for @undo_button.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo_button;

  /// No description provided for @files_added_message.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file added} other{{count} files added}}'**
  String files_added_message(int count);

  /// No description provided for @new_pdf_message.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{New PDF with 1 file} other{New PDF with {count} files}}'**
  String new_pdf_message(int count);

  /// No description provided for @new_pdf_button.
  ///
  /// In en, this message translates to:
  /// **'New PDF'**
  String get new_pdf_button;

  /// No description provided for @add_to_previous_button.
  ///
  /// In en, this message translates to:
  /// **'Add to previous'**
  String get add_to_previous_button;

  /// No description provided for @recent_title.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent_title;

  /// No description provided for @images_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image} other{{count} images}}'**
  String images_count(int count);

  /// No description provided for @delete_file_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String delete_file_tooltip(String name);

  /// No description provided for @delete_pdf_question.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This cannot be undone.'**
  String delete_pdf_question(String name);

  /// No description provided for @delete_button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete_button;

  /// No description provided for @privacy_policy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacy_policy;

  /// No description provided for @file_removed_message.
  ///
  /// In en, this message translates to:
  /// **'File ({path}) removed.'**
  String file_removed_message(Object path);

  /// No description provided for @failed_open_file.
  ///
  /// In en, this message translates to:
  /// **'Failed to open file. Error: ({error}).'**
  String failed_open_file(Object error);

  /// No description provided for @success_save_file.
  ///
  /// In en, this message translates to:
  /// **'File saved successfully!'**
  String get success_save_file;

  /// No description provided for @unsupported_files_message.
  ///
  /// In en, this message translates to:
  /// **'Unsupported files were skipped: ({names}). Only PDF, PNG, JPG and HEIC can be added.'**
  String unsupported_files_message(String names);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
