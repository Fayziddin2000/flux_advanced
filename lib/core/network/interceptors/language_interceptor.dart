import 'package:dio/dio.dart';

import '../../constants/api_constants.dart';
import '../../services/language_service.dart';

class LanguageInterceptor extends Interceptor {
  LanguageInterceptor(this._language);

  final LanguageService _language;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[ApiConstants.acceptLanguage] = _language.current;
    handler.next(options);
  }
}
