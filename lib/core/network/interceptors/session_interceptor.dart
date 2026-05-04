import 'dart:async';

import 'package:dio/dio.dart';

import '../../services/token_service.dart';

/// Cleared when a 401 reaches the interceptor. The application listens
/// to [onSessionExpired] to navigate the user back to the auth flow.
class SessionInterceptor extends Interceptor {
  SessionInterceptor(this._tokens);

  final TokenService _tokens;
  final StreamController<void> _expired = StreamController<void>.broadcast();

  Stream<void> get onSessionExpired => _expired.stream;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await _tokens.clear();
      _expired.add(null);
    }
    handler.next(err);
  }

  Future<void> dispose() => _expired.close();
}
