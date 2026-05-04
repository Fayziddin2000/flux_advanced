import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  LanguageService(this._prefs);

  static const String _key = 'flux.language';
  static const String defaultCode = 'en';
  static const List<String> supported = ['en', 'uz', 'ru'];

  final SharedPreferences _prefs;

  String get current => _prefs.getString(_key) ?? defaultCode;

  Future<void> set(String code) async {
    if (!supported.contains(code)) return;
    await _prefs.setString(_key, code);
  }
}
