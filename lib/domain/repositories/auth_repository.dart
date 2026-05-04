import '../../core/resources/data_state.dart';
import '../entities/auth/auth_session_entity.dart';
import '../entities/auth/user_entity.dart';

abstract class AuthRepository {
  /// Mock OTP delivery — simulates a real `/auth/send-otp` call.
  Future<DataState<void>> sendOtp(String phoneNumber);

  /// Verify OTP and exchange it for a real token via dummyjson `/auth/login`.
  /// Any 4-digit code is accepted by the demo backend.
  Future<DataState<AuthSessionEntity>> verifyOtp({
    required String phoneNumber,
    required String code,
  });

  Future<DataState<UserEntity>> getCurrentUser();

  Future<DataState<void>> logout();
}
