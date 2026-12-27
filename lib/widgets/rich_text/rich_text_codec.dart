import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart';

/// Text ready to store: Quill Delta JSON and its plain text.
typedef RichTextValue = ({String json, String plain});

/// Parses stored Delta JSON. Anything unreadable is shown as plain text.
Document decodeRichText(String? json) {
  if (json == null || json.trim().isEmpty) return Document();
  try {
    return Document.fromJson(jsonDecode(json) as List<dynamic>);
  } catch (_) {
    return Document()..insert(0, json);
  }
}

RichTextValue encodeRichText(Document document) => (
  json: jsonEncode(document.toDelta().toJson()),
  plain: document.toPlainText().trim(),
);
