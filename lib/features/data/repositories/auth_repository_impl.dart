import '../../../core/network/safe_api_call.dart';
import '../../../core/resources/data_state.dart';
import '../../../core/services/token_service.dart';
import '../../../domain/entities/auth/auth_session_entity.dart';
import '../../../domain/entities/auth/user_entity.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../data_sources/remote/auth_api_service.dart';
import '../models/auth/login_response_model.dart';
import '../models/auth/user_model.dart';

/// dummyjson does not implement OTP — we simulate it locally and exchange
/// the OTP for a real token by calling `/auth/login` with a fixed demo
/// account. This keeps subsequent authenticated calls (`/auth/me`) real.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._tokens);

  static const String _demoUsername = 'emilys';
  static const String _demoPassword = 'emilyspass';

  final AuthApiService _api;
  final TokenService _tokens;

  @override
  Future<DataState<void>> sendOtp(String phoneNumber) async {
    if (phoneNumber.replaceAll(RegExp(r'\D'), '').length < 9) {
      return const DataFailure(message: 'Please enter a valid phone number.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return const DataSuccess(null);
  }

  @override
  Future<DataState<AuthSessionEntity>> verifyOtp({
    required String phoneNumber,
    required String code,
  }) async {
    if (code.length != 4) {
      return const DataFailure(message: 'Code must be 4 digits.');
    }

    final result = await safeApiCall(
      () => _api.login({
        'username': _demoUsername,
        'password': _demoPassword,
        'expiresInMins': 60,
      }),
      LoginResponseModel.fromJson,
    );

    return switch (result) {
      DataSuccess(:final data) => () async {
        await _tokens.save(
          access: data.accessToken,
          refresh: data.refreshToken,
        );
        return DataSuccess(
          AuthSessionEntity(
            accessToken: data.accessToken,
            refreshToken: data.refreshToken,
            user: UserEntity(
              id: data.id,
              firstName: data.firstName,
              lastName: data.lastName,
              email: data.email,
              username: data.username,
              image: data.image,
            ),
          ),
        );
      }(),
      DataFailure(:final message, :final code) =>
        DataFailure<AuthSessionEntity>(message: message, code: code),
    };
  }

  @override
  Future<DataState<UserEntity>> getCurrentUser() {
    return safeApiCall(_api.me, (json) => UserModel.fromJson(json).toEntity());
  }

  @override
  Future<DataState<void>> logout() async {
    await _tokens.clear();
    return const DataSuccess(null);
  }
}
