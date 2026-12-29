import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<Uint8List?> pickFile(List<String> extensions) async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: extensions,
  );
  return file?.readAsBytes();
}
