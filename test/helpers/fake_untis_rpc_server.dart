import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A request seen by the fake server; JSON-RPC bodies are split into
/// [rpcMethod] and the first entry of `params`.
typedef Req = ({
  String httpMethod,
  Uri uri,
  Map<String, dynamic> headers,
  String? rpcMethod,
  Map<String, Object?>? params,
});
typedef Resp = ({int status, Object? body});

/// Serves JSON-RPC POSTs and REST GETs.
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
    String? m;
    Map<String, Object?>? p;
    if (bytes.isNotEmpty) {
      final j = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
      m = j['method'] as String;
      p = (j['params'] as List).first as Map<String, Object?>;
    }
    final req = (
      httpMethod: o.method,
      uri: o.uri,
      headers: o.headers,
      rpcMethod: m,
      params: p,
    );
    requests.add(req);
    final r = handler(req);
    return ResponseBody.fromString(
      r.body is String ? r.body as String : jsonEncode(r.body),
      r.status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Resp rpc(Object? result) =>
    (status: 200, body: {'id': '1', 'jsonrpc': '2.0', 'result': result});
