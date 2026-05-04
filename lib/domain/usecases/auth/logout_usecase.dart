import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../repositories/auth_repository.dart';

class LogoutUseCase extends UseCase<void, NoParams> {
  LogoutUseCase(this._repo);

  final AuthRepository _repo;

  @override
  Future<DataState<void>> call(NoParams params) => _repo.logout();
}
