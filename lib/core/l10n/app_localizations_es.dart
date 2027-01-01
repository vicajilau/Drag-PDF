// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get restart_app_tooltip => 'Empezar de nuevo';

  @override
  String get add_new_files_tooltip => 'Añadir ficheros';

  @override
  String get order_title => 'Ordena las páginas';

  @override
  String get order_hint => 'Mantén pulsada una para moverla';

  @override
  String get order_hint_desktop => 'Arrástralas para moverlas';

  @override
  String get empty_title => 'Junta tus papeles en un PDF';

  @override
  String get empty_subtitle =>
      'Fotos, escaneos y PDF, en el orden que quieras.';

  @override
  String get empty_subtitle_desktop =>
      'Suelta aquí PDF e imágenes, en el orden que quieras.';

  @override
  String get drop_title => 'Suéltalos aquí';

  @override
  String get scan_button => 'Escanear documento';

  @override
  String get photos_button => 'Fotos';

  @override
  String get files_button => 'Ficheros';

  @override
  String create_pdf_button(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Crear PDF con $count ficheros',
      one: 'Crear PDF con 1 fichero',
    );
    return '$_temp0';
  }

  @override
  String get create_images_from_pdf_button => 'Convertir en imágenes';

  @override
  String get done_title => '¡Listo!';

  @override
  String get file_name_label => 'Nombre del fichero';

  @override
  String get share_button => 'Compartir';

  @override
  String get save_button => 'Guardar';

  @override
  String get open_button => 'Abrir';

  @override
  String get back_button => 'Volver';

  @override
  String get new_button => 'Nuevo';

  @override
  String remove_file_tooltip(String name) {
    return 'Quitar $name';
  }

  @override
  String get move_earlier => 'Mover antes';

  @override
  String get move_later => 'Mover después';

  @override
  String get undo_button => 'Deshacer';

  @override
  String files_added_message(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos añadidos',
      one: '1 archivo añadido',
    );
    return '$_temp0';
  }

  @override
  String new_pdf_message(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PDF nuevo con $count archivos',
      one: 'PDF nuevo con 1 archivo',
    );
    return '$_temp0';
  }

  @override
  String get new_pdf_button => 'PDF nuevo';

  @override
  String get add_to_previous_button => 'Añadir al anterior';

  @override
  String get recent_title => 'Recientes';

  @override
  String images_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imágenes',
      one: '1 imagen',
    );
    return '$_temp0';
  }

  @override
  String delete_file_tooltip(String name) {
    return 'Borrar $name';
  }

  @override
  String delete_pdf_question(String name) {
    return '¿Borrar $name? No se puede deshacer.';
  }

  @override
  String get delete_button => 'Borrar';

  @override
  String get privacy_policy => 'Política de privacidad';

  @override
  String file_removed_message(Object path) {
    return 'Fichero ($path) eliminado.';
  }

  @override
  String failed_open_file(Object error) {
    return 'Falló al abrir el fichero. Error: ($error).';
  }

  @override
  String get success_save_file => '¡Fichero guardado con éxito!';

  @override
  String unsupported_files_message(String names) {
    return 'Se han omitido ficheros no compatibles: ($names). Solo se pueden añadir PDF, PNG, JPG y HEIC.';
  }
}
