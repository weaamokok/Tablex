// Exports saveFile(filename, bytes) → Future<bool>.
// Web: triggers a browser download via package:web.
// Native: opens a save-file dialog via file_picker, which writes the file.
export 'file_save_native.dart' if (dart.library.html) 'file_save_web.dart';
