class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  static const int connectTimeoutMs = 15 * 1000;
  static const int receiveTimeoutMs = 15 * 1000;

  static const String authorization = 'Authorization';
  static const String contentType = 'Content-Type';
  static const String accept = 'Accept';
  static const String acceptLanguage = 'Accept-Language';

  static const String sessionExpired = 'UNAUTHORIZED';
}
