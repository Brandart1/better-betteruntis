import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A request seen by the fake server; [json] is the decoded request body.
typedef Req = ({
  String method,
  Uri uri,
  Map<String, dynamic> headers,
  Map<String, Object?>? json,
});
typedef Resp = ({int status, Object? body, Map<String, List<String>> headers});

Resp ok(Object? body) => (status: 200, body: body, headers: const {});
Resp rpc(Object? result) => ok({'id': '1', 'jsonrpc': '2.0', 'result': result});

/// The answer of `getUserData2017` on the classic web client: sets the
/// `JSESSIONID` (and a trace id) cookie.
Resp webSessionResponse({String id = 'S'}) => (
  status: 200,
  body: {'id': '1', 'jsonrpc': '2.0', 'result': {}},
  headers: {
    'set-cookie': [
      'JSESSIONID=$id; Path=/WebUntis; Secure; HttpOnly',
      'traceId=t1; Path=/',
    ],
  },
);

/// The answer of `/WebUntis/api/app/config` with tenant and CSRF token.
Resp appConfigResponse({
  String csrfToken = 'CSRF-SECRET',
  int tenantId = 4711,
}) => ok({
  'data': {
    'tenant': {'id': tenantId},
    'csrfHeader': 'X-CSRF-TOKEN',
    'csrfToken': csrfToken,
  },
});

/// A dio adapter that answers every request through [handler] and records it
/// in [requests].
class Adapter implements HttpClientAdapter {
  Adapter(this.handler);
  final Resp Function(Req r) handler;
  final requests = <Req>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final c in requestStream) {
        bytes.addAll(c);
      }
    }
    final req = (
      method: o.method,
      uri: o.uri,
      headers: o.headers,
      json: bytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(bytes)) as Map<String, Object?>,
    );
    requests.add(req);
    final r = handler(req);
    return ResponseBody.fromString(
      r.body is String ? r.body as String : jsonEncode(r.body),
      r.status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
        ...r.headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
