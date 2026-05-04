import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../entities/auth/auth_session_entity.dart';
import '../../repositories/auth_repository.dart';

class VerifyOtpParams {
  const VerifyOtpParams({required this.phoneNumber, required this.code});

  final String phoneNumber;
  final String code;
}

class VerifyOtpUseCase extends UseCase<AuthSessionEntity, VerifyOtpParams> {
  VerifyOtpUseCase(this._repo);

  final AuthRepository _repo;

  @override
  Future<DataState<AuthSessionEntity>> call(VerifyOtpParams params) =>
      _repo.verifyOtp(phoneNumber: params.phoneNumber, code: params.code);
}
