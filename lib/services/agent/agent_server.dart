import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'package:task_manager/services/agent/agent_tools.dart';
import 'package:task_manager/services/db/db_exceptions.dart';

/// Lets agents on this computer use [AgentTools] over the Model Context
/// Protocol (MCP), as plain JSON over HTTP.
///
/// Safe by design: it only listens on this computer, needs a secret token,
/// refuses requests made by web pages, and is off until the user turns it on.
///
/// It keeps no sessions. Clients of protocol 2026-07-28 send their version
/// with each request; older ones start with `initialize`.
class AgentServer {
  AgentServer(this._tools, {this.port = defaultPort});

  static const int defaultPort = 47600;
  static const String _latest = '2026-07-28';
  static const List<String> _legacy = [
    '2025-11-25',
    '2025-06-18',
    '2025-03-26',
  ];
  static const int _maxBody = 1024 * 1024;
  static const String _meta = 'io.modelcontextprotocol';

  /// Only desktop apps can be reached by other programs.
  static bool get supported =>
      !kIsWeb &&
      const {
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
      }.contains(defaultTargetPlatform);

  /// A new secret for an agent to identify itself with.
  static String newToken() {
    final random = Random.secure();
    return base64Url
        .encode([for (var i = 0; i < 24; i++) random.nextInt(256)])
        .replaceAll('=', '');
  }

  final AgentTools _tools;
  final int port;
  final StreamController<void> _proposed = StreamController.broadcast();
  final StreamController<void> _changed = StreamController.broadcast();
  Timer? _telling;
  HttpServer? _server;
  String _token = '';

  /// Tells when an agent has handed in a proposal.
  Stream<void> get proposed => _proposed.stream;

  /// Tells when agents have changed data. Several changes in a row are told
  /// once, so the app does not load everything again for each.
  Stream<void> get changed => _changed.stream;

  /// Port in use; null while stopped.
  int? get activePort => _server?.port;

  String get url => 'http://127.0.0.1:${activePort ?? port}/mcp';

  /// Starts listening. Throws a [SocketException] when the port is taken.
  Future<void> start(String token) async {
    if (token.isEmpty) throw ArgumentError('An empty token protects nothing');
    _token = token;
    if (_server != null) return;
    final HttpServer server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      port,
    );
    _server = server;
    server.listen((r) => unawaited(_handle(r)));
  }

  Future<void> stop() async {
    final HttpServer? server = _server;
    _server = null;
    await server?.close(force: true);
  }

  Future<void> dispose() async {
    await stop();
    _telling?.cancel();
    await _proposed.close();
    await _changed.close();
  }

  Future<void> _handle(HttpRequest request) async {
    try {
      final (int status, Json? body) = await _answer(request);
      request.response.statusCode = status;
      if (status == HttpStatus.unauthorized) {
        request.response.headers.set('WWW-Authenticate', 'Bearer');
      }
      if (body != null) {
        request.response.headers.contentType = ContentType.json;
        request.response.write(jsonEncode(body));
      }
      await request.response.close();
    } catch (error, stack) {
      // The other side hung up, or a bug: neither may stop the server.
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'agent server',
        ),
      );
    }
  }

  Future<(int, Json?)> _answer(HttpRequest request) async {
    // Browsers send an origin; agents do not. This stops web pages from
    // reaching the server through the user's browser.
    if (request.headers.value('origin') != null || !_isLocalHost(request)) {
      return (HttpStatus.forbidden, null);
    }
    if (request.uri.path != '/mcp') return (HttpStatus.notFound, null);
    if (!_isAuthorized(request.headers.value('authorization'))) {
      return (HttpStatus.unauthorized, null);
    }
    if (request.method != 'POST') {
      request.response.headers.set('Allow', 'POST');
      return (HttpStatus.methodNotAllowed, null);
    }
    final bytes = BytesBuilder(copy: false);
    var size = 0;
    // Read to the end even when too long, so the answer can be received.
    await for (final List<int> chunk in request) {
      size += chunk.length;
      if (size <= _maxBody) bytes.add(chunk);
    }
    if (size > _maxBody) return (HttpStatus.requestEntityTooLarge, null);
    final Object? message;
    try {
      message = jsonDecode(utf8.decode(bytes.takeBytes()));
    } on FormatException {
      return (HttpStatus.badRequest, _error(null, -32700, 'Not valid JSON'));
    }
    if (message case {'jsonrpc': '2.0', 'method': final String method}) {
      final Object? params = (message as Json)['params'];
      if (!message.containsKey('id')) return (HttpStatus.accepted, null);
      return _dispatch(
        message['id'],
        method,
        params is Json ? params : const {},
        request.headers,
      );
    }
    return (HttpStatus.badRequest, _error(null, -32600, 'Not a request'));
  }

  bool _isLocalHost(HttpRequest request) =>
      const {'127.0.0.1', 'localhost'}.contains(request.headers.host);

  bool _isAuthorized(String? header) {
    final expected = 'Bearer $_token';
    if (header == null || header.length != expected.length) return false;
    // Takes equally long for every wrong token.
    var difference = 0;
    for (var i = 0; i < expected.length; i++) {
      difference |= header.codeUnitAt(i) ^ expected.codeUnitAt(i);
    }
    return difference == 0;
  }

  Future<(int, Json?)> _dispatch(
    Object? id,
    String method,
    Json params,
    HttpHeaders headers,
  ) async {
    final Object? meta = params['_meta'];
    final Object? version = meta is Json
        ? meta['$_meta/protocolVersion']
        : null;
    final bool modern = version != null || method == 'server/discover';
    if (modern) {
      if (version != _latest) {
        return (
          HttpStatus.badRequest,
          _error(id, -32022, 'Unsupported protocol version', {
            'supported': const [_latest, ..._legacy],
            'requested': version,
          }),
        );
      }
      final String? wrong = _headerProblem(method, params, headers);
      if (wrong != null) {
        return (HttpStatus.badRequest, _error(id, -32020, wrong));
      }
    }
    Json result(Json value, {bool cached = false}) => {
      'jsonrpc': '2.0',
      'id': id,
      'result': {
        ...value,
        if (modern) ...{
          'resultType': 'complete',
          if (cached) ...{'ttlMs': 300000, 'cacheScope': 'private'},
          '_meta': {'$_meta/serverInfo': _info},
        },
      },
    };
    switch (method) {
      case 'server/discover':
        return (
          HttpStatus.ok,
          result({
            'supportedVersions': const [_latest, ..._legacy],
            'capabilities': _capabilities,
            'instructions': AgentTools.instructions,
          }, cached: true),
        );
      case 'initialize':
        final Object? wanted = params['protocolVersion'];
        return (
          HttpStatus.ok,
          result({
            'protocolVersion': _legacy.contains(wanted)
                ? wanted
                : _legacy.first,
            'capabilities': _capabilities,
            'serverInfo': _info,
            'instructions': AgentTools.instructions,
          }),
        );
      case 'ping':
        return (HttpStatus.ok, result(const {}));
      case 'tools/list':
        return (
          HttpStatus.ok,
          result({'tools': AgentTools.definitions}, cached: true),
        );
      case 'tools/call':
        final Object? name = params['name'];
        final Object? arguments =
            params['arguments'] ?? const <String, dynamic>{};
        if (name is! String || !AgentTools.exists(name) || arguments is! Json) {
          return (
            modern ? HttpStatus.badRequest : HttpStatus.ok,
            _error(id, -32602, 'Unknown tool or wrong arguments: $name'),
          );
        }
        return (HttpStatus.ok, result(await _call(name, arguments)));
      default:
        return (
          modern ? HttpStatus.notFound : HttpStatus.ok,
          _error(id, -32601, 'Unknown method $method'),
        );
    }
  }

  static const Json _capabilities = {'tools': <String, dynamic>{}};
  static const Json _info = {
    'name': 'task-manager',
    'title': 'Task Manager',
    'version': '1.0.0',
  };

  /// The headers repeat parts of the body and must agree with it.
  static String? _headerProblem(String method, Json params, HttpHeaders h) {
    if (h.value('mcp-protocol-version') != _latest) {
      return 'The MCP-Protocol-Version header does not match the request';
    }
    if (h.value('mcp-method') != method) {
      return 'The Mcp-Method header does not match the request';
    }
    if (method == 'tools/call' && h.value('mcp-name') != params['name']) {
      return 'The Mcp-Name header does not match the request';
    }
    return null;
  }

  void _tellChanged() {
    if (_telling?.isActive ?? false) return;
    _telling = Timer(const Duration(milliseconds: 150), () {
      if (!_changed.isClosed) _changed.add(null);
    });
  }

  Future<Json> _call(String name, Json arguments) async {
    try {
      final Object answer = await _tools.call(name, arguments);
      if (name == AgentTools.proposeChanges) _proposed.add(null);
      return {
        'content': [
          {'type': 'text', 'text': jsonEncode(answer)},
        ],
        'isError': false,
      };
    } on DbException catch (e) {
      return _failed(describeDbException(e));
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'agent server',
        ),
      );
      return _failed('Something went wrong in the app');
    } finally {
      // Also after a failure: a part may have been written.
      if (AgentTools.writes(name)) _tellChanged();
    }
  }

  static Json _failed(String text) => {
    'content': [
      {'type': 'text', 'text': text},
    ],
    'isError': true,
  };

  static Json _error(Object? id, int code, String message, [Json? data]) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message, 'data': ?data},
  };
}
