import 'package:dio/dio.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../constants/api_constants.dart';
import '../services/language_service.dart';
import '../services/token_service.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/language_interceptor.dart';
import 'interceptors/session_interceptor.dart';

class DioClient {
  DioClient._();

  static Dio create({
    required TokenService tokenService,
    required LanguageService languageService,
    required SessionInterceptor sessionInterceptor,
    required Talker talker,
    String? baseUrl,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? ApiConstants.baseUrl,
        connectTimeout: const Duration(
          milliseconds: ApiConstants.connectTimeoutMs,
        ),
        receiveTimeout: const Duration(
          milliseconds: ApiConstants.receiveTimeoutMs,
        ),
        validateStatus: (status) => status != null && status < 400,
        headers: const {
          ApiConstants.contentType: 'application/json',
          ApiConstants.accept: 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(tokenService),
      LanguageInterceptor(languageService),
      sessionInterceptor,
      TalkerDioLogger(
        talker: talker,
        settings: const TalkerDioLoggerSettings(
          printRequestHeaders: false,
          printResponseHeaders: false,
          printRequestData: true,
          printResponseData: false,
        ),
      ),
    ]);

    return dio;
  }
}
