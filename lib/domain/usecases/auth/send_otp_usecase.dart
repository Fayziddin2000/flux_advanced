import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../repositories/auth_repository.dart';

class SendOtpUseCase extends UseCase<void, String> {
  SendOtpUseCase(this._repo);

  final AuthRepository _repo;

  @override
  Future<DataState<void>> call(String phoneNumber) =>
      _repo.sendOtp(phoneNumber);
}
