import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

/// Saving and opening text files through the system dialogs.
abstract interface class FileService {
  /// Asks where to save (a download on web). False when cancelled.
  Future<bool> saveText(String fileName, String text);

  /// Content of a file the user picks. Null when cancelled.
  Future<String?> pickText();
}

/// [FileService] backed by file_picker.
class DeviceFileService implements FileService {
  @override
  Future<bool> saveText(String fileName, String text) async {
    final Uri? saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: utf8.encode(text),
      mimeType: 'application/json',
      dialogTitle: 'Save backup',
    );
    // Browsers don't report where a download went.
    return kIsWeb || saved != null;
  }

  @override
  Future<String?> pickText() async {
    final PlatformFile? file = await FilePicker.pickFile(
      dialogTitle: 'Open backup',
    );
    if (file == null) return null;
    final bytes = <int>[
      await for (final chunk in file.readAsByteStream()) ...chunk,
    ];
    return utf8.decode(bytes, allowMalformed: true);
  }
}
