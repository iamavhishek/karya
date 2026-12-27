import 'dart:convert';

typedef _Op = Map<String, dynamic>;

/// Rich text as agents write and read it. Text is stored as Quill Delta JSON;
/// agents use Markdown, so formatting survives when they edit it.
///
/// Every line stays a line. Supports what the text editor offers: headings,
/// bold, italic, underline (`<u>`), strikethrough, inline code, links, lists,
/// check lists, quotes and code blocks.
({String json, String plain}) markdownToRichText(String markdown) {
  final ops = <_Op>[];
  final plain = StringBuffer();
  void line(String text, _Op block, {bool raw = false}) {
    final List<_Op> spans = raw
        ? [
            if (text.isNotEmpty) {'insert': text},
          ]
        : _inline(text, const {});
    for (final s in spans) {
      plain.write(s['insert']);
    }
    plain.write('\n');
    ops
      ..addAll(spans)
      ..add({'insert': '\n', if (block.isNotEmpty) 'attributes': block});
  }

  var code = false;
  for (final String text in const LineSplitter().convert(markdown.trim())) {
    if (text.trimLeft().startsWith('```')) {
      code = !code;
    } else if (code) {
      line(text, const {'code-block': true}, raw: true);
    } else {
      final (String rest, _Op block) = _block(text);
      line(rest, block);
    }
  }
  if (ops.isEmpty) ops.add({'insert': '\n'});
  return (json: jsonEncode(ops), plain: plain.toString().trim());
}

final RegExp _heading = RegExp(r'^(#{1,6})\s+(.*)$');
final RegExp _quote = RegExp(r'^>\s?(.*)$');
final RegExp _check = RegExp(r'^(\s*)[-*+]\s+\[([ xX])\]\s+(.*)$');
final RegExp _bullet = RegExp(r'^(\s*)[-*+]\s+(.*)$');
final RegExp _ordered = RegExp(r'^(\s*)\d{1,9}[.)]\s+(.*)$');

/// Text of a line, and what kind of line it is.
(String, _Op) _block(String line) {
  _Op list(String kind, String indent) => {
    'list': kind,
    if (indent.length ~/ 2 case final int depth when depth > 0)
      'indent': depth.clamp(1, 8),
  };
  if (_heading.firstMatch(line) case final m?) {
    return (m[2]!, {'header': m[1]!.length});
  }
  if (_quote.firstMatch(line) case final m?) {
    return (m[1]!, const {'blockquote': true});
  }
  if (_check.firstMatch(line) case final m?) {
    return (m[3]!, list(m[2] == ' ' ? 'unchecked' : 'checked', m[1]!));
  }
  if (_bullet.firstMatch(line) case final m?) {
    return (m[2]!, list('bullet', m[1]!));
  }
  if (_ordered.firstMatch(line) case final m?) {
    return (m[2]!, list('ordered', m[1]!));
  }
  return (line, const {});
}

final RegExp _span = RegExp(
  r'\\([!-/:-@\[-`{-~])' // 1: escaped sign
  r'|`([^`]+)`' // 2: code
  r'|\*\*(?=\S)(.+?)(?<=\S)\*\*(?!\*)' // 3: bold
  r'|~~(?=\S)(.+?)(?<=\S)~~' // 4: strikethrough
  r'|<u>(.+?)</u>' // 5: underline
  r'|\*(?=[^\s*])(.+?)(?<=\S)\*(?!\*)' // 6: italic
  r'|(?<!\w)_(?=\S)(.+?)(?<=\S)_(?!\w)' // 7: italic
  r'|\[([^\]]+)\]\(((?:https?://|mailto:)[^\s)]+)\)', // 8, 9: link
);

List<_Op> _inline(String text, _Op style) {
  final ops = <_Op>[];
  void add(String part, _Op attributes) {
    if (part.isEmpty) return;
    final _Op? last = ops.lastOrNull;
    if (last != null &&
        jsonEncode(last['attributes'] ?? const <String, dynamic>{}) ==
            jsonEncode(attributes)) {
      last['insert'] = '${last['insert']}$part';
    } else {
      ops.add({
        'insert': part,
        if (attributes.isNotEmpty) 'attributes': attributes,
      });
    }
  }

  void nested(String part, _Op more) {
    for (final _Op o in _inline(part, {...style, ...more})) {
      add(o['insert'] as String, (o['attributes'] as _Op?) ?? const {});
    }
  }

  var end = 0;
  for (final RegExpMatch m in _span.allMatches(text)) {
    add(text.substring(end, m.start), style);
    end = m.end;
    if (m[1] case final sign?) {
      add(sign, style);
    } else if (m[2] case final code?) {
      add(code, {...style, 'code': true});
    } else if (m[3] case final part?) {
      nested(part, const {'bold': true});
    } else if (m[4] case final part?) {
      nested(part, const {'strike': true});
    } else if (m[5] case final part?) {
      nested(part, const {'underline': true});
    } else if (m[6] ?? m[7] case final part?) {
      nested(part, const {'italic': true});
    } else if (m[8] case final part?) {
      nested(part, {'link': m[9]});
    }
  }
  add(text.substring(end), style);
  return ops;
}

/// Stored rich text as Markdown. [plain] is used when [json] cannot be read.
String richTextToMarkdown(String? json, String plain) {
  if (json == null || json.trim().isEmpty) return plain;
  final List<dynamic> ops;
  try {
    ops = jsonDecode(json) as List<dynamic>;
  } catch (_) {
    return plain;
  }
  final lines = <String>[];
  final numbers = <int, int>{};
  var code = false;
  var current = StringBuffer();
  var raw = StringBuffer();
  void endLine(_Op block) {
    final bool isCode = block['code-block'] != null;
    if (isCode != code) {
      lines.add('```');
      code = isCode;
    }
    final int depth = block['indent'] is int ? block['indent'] as int : 0;
    final Object? list = block['list'];
    if (list == 'ordered') {
      numbers.removeWhere((d, _) => d > depth);
      numbers[depth] = (numbers[depth] ?? 0) + 1;
    } else if (list == null) {
      numbers.clear();
    }
    final String pad = '  ' * depth;
    final String text = current.toString();
    lines.add(switch (block) {
      _ when isCode => raw.toString(),
      {'header': final int level} => '${'#' * level} $text',
      {'blockquote': _} => '> $text',
      {'list': 'ordered'} => '$pad${numbers[depth]}. $text',
      {'list': 'checked'} => '$pad- [x] $text',
      {'list': 'unchecked'} => '$pad- [ ] $text',
      {'list': _} => '$pad- $text',
      _ => _notABlock(text),
    });
    current = StringBuffer();
    raw = StringBuffer();
  }

  for (final Object? op in ops) {
    if (op is! _Op) continue;
    final Object? insert = op['insert'];
    if (insert is! String) continue;
    final _Op attributes = (op['attributes'] as _Op?) ?? const {};
    for (final (i, String part) in insert.split('\n').indexed) {
      if (i > 0) endLine(attributes);
      raw.write(part);
      current.write(_styled(part, attributes));
    }
  }
  if (raw.isNotEmpty) endLine(const {});
  if (code) lines.add('```');
  return lines.join('\n').trimRight();
}

/// Ordinary text that happens to look like a heading or list stays text.
String _notABlock(String line) {
  if (line.trimLeft().startsWith('```')) {
    return line.replaceFirst('```', r'\`\`\`');
  }
  if (_ordered.hasMatch(line)) {
    return line.replaceFirstMapped(RegExp('[.)]'), (m) => '\\${m[0]}');
  }
  if (_block(line).$2.isEmpty) return line;
  return line.replaceFirstMapped(RegExp(r'\S'), (m) => '\\${m[0]}');
}

String _styled(String text, _Op a) {
  if (text.trim().isEmpty) return text;
  if (a['code'] != null && !text.contains('`')) return '`$text`';
  // Signs only need escaping when they would be read as formatting.
  final List<_Op> read = _inline(text, const {});
  final bool safe =
      read.length == 1 &&
      read.first['insert'] == text &&
      read.first['attributes'] == null;
  String out = safe
      ? text
      : text.replaceAllMapped(RegExp(r'[\\`*_~<\[\]]'), (m) => '\\${m[0]}');
  final String core = out.trim();
  final int start = out.indexOf(core);
  final (String before, String after) = (
    out.substring(0, start),
    out.substring(start + core.length),
  );
  out = core;
  if (a['bold'] != null) out = '**$out**';
  if (a['italic'] != null) out = '*$out*';
  if (a['strike'] != null) out = '~~$out~~';
  if (a['underline'] != null) out = '<u>$out</u>';
  if (a['link'] case final String link) out = '[$out]($link)';
  return '$before$out$after';
}
