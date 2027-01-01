## 5.0.0
### Features & UI
* New design: the files are a grid of numbered page thumbnails that can be dragged into order.
* New screen to name, share, save and open what has been created.
* Receive PDFs and images shared from other apps on Android.
* List of recent PDFs and image conversions.
* Undo the removal of a file.
* New app icon and fonts.

### Fixes
* Fixed adding files with the button on web.
* Fixed several problems with file handling.

### Build & Dependencies
* Upgraded to Flutter 3.50 and `pdf_combiner` 7.0.0, and updated the other dependencies.

## 4.1.0
### Features & UI
* Implemented adaptive layout architecture with platform-specific components and refactored the file management UI.
* Enabled tap-to-open functionality for non-desktop (mobile) platforms in the file selector card.
* Modernized the application theme and updated the localization accessor pattern.
* Updated application icons.
* Hidden the floating action button when output files already exist.

### Performance & Architecture
* Refactored `PdfCombinerViewModel` into a `ChangeNotifier` to enable more efficient reactive UI updates.

### Fixes
* Fixed desktop layout check to properly exclude mobile platforms on large viewport sizes.

### Build & Dependencies
* Updated key dependencies (including `cunning_document_scanner` to `2.3.0`, `file_picker` to `11.0.1`, and `pdf_combiner` to `6.1.0`).
* Upgraded Gradle, Android Gradle Plugin, NDK version, and aligned Kotlin to version `2.2.21`.
* Updated iOS deployment target, configured scene manifest, and refreshed project build settings.
* Removed redundant CocoaPods configuration for Darwin platforms in favor of modern setup.

## 4.0.2
### General
* Update dependencies

## 4.0.0
### General
* Fixed an issue where app was not going back properly. [#1](https://github.com/vicajilau/Drag-PDF/pull/1)
* Added license.
* Removed Firebase.
* Added Privacy.
* Simplified flows.