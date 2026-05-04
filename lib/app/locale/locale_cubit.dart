import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/language_service.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._language) : super(Locale(_language.current));

  static const List<Locale> supported = [
    Locale('en'),
    Locale('uz'),
    Locale('ru'),
  ];

  final LanguageService _language;

  Future<void> set(Locale locale) async {
    if (!supported.any((l) => l.languageCode == locale.languageCode)) return;
    emit(locale);
    await _language.set(locale.languageCode);
  }
}
