import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<void> saveFile(String filename, Uint8List bytes) async {
  final extensions = [filename.split('.').last];

  // The picker writes the bytes itself on every native platform.
  await FilePicker.saveFile(
    dialogTitle: 'Save $filename',
    fileName: filename,
    bytes: bytes,
    darwinOptions: DarwinOptions(saveExtensions: extensions),
    windowsOptions: WindowsOptions(saveExtensions: extensions),
    linuxOptions: LinuxOptions(saveExtensions: extensions),
  );
}
