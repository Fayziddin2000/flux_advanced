import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenService {
  TokenService(this._storage);

  static const String _accessKey = 'flux.access_token';
  static const String _refreshKey = 'flux.refresh_token';

  final FlutterSecureStorage _storage;
  String? _access;
  String? _refresh;

  String? get token => _access;
  String? get refreshToken => _refresh;
  bool get isAuthenticated => _access != null && _access!.isNotEmpty;

  Future<void> init() async {
    try {
      _access = await _storage.read(key: _accessKey);
      _refresh = await _storage.read(key: _refreshKey);
    } catch (_) {
      _access = null;
      _refresh = null;
    }
  }

  Future<void> save({required String access, String? refresh}) async {
    _access = access;
    _refresh = refresh;
    await _storage.write(key: _accessKey, value: access);
    if (refresh != null) {
      await _storage.write(key: _refreshKey, value: refresh);
    }
  }

  Future<void> clear() async {
    _access = null;
    _refresh = null;
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
