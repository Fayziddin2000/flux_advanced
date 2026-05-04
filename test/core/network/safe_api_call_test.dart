import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flux_advanced/core/network/safe_api_call.dart';
import 'package:flux_advanced/core/resources/data_state.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('safeApiCall', () {
    test('DataSuccess on valid map', () async {
      final r = await safeApiCall<int>(
        () async => mockHttpResponse({'value': 42}),
        (json) => json['value'] as int,
      );
      expect(r, isA<DataSuccess<int>>());
      expect((r as DataSuccess<int>).data, 42);
    });

    test('DataFailure with code on server error envelope', () async {
      final r = await safeApiCall<int>(
        () async => throw dioException(
          statusCode: 400,
          responseData: {
            'error': {'message': 'Bad', 'code': 'BAD'},
          },
        ),
        (json) => 0,
      );
      expect(r, isA<DataFailure<int>>());
      expect((r as DataFailure<int>).code, 'BAD');
    });

    test('Timeout maps to a friendly message', () async {
      final r = await safeApiCall<int>(
        () async =>
            throw dioException(type: DioExceptionType.connectionTimeout),
        (json) => 0,
      );
      expect((r as DataFailure<int>).message, contains('timed out'));
    });

    test('401 maps to session-expired', () async {
      final r = await safeApiCall<int>(
        () async => throw dioException(statusCode: 401, responseData: ''),
        (json) => 0,
      );
      expect((r as DataFailure<int>).message, contains('Session expired'));
    });
  });
}
