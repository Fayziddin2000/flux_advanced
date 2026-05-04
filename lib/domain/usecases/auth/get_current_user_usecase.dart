import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../entities/auth/user_entity.dart';
import '../../repositories/auth_repository.dart';

class GetCurrentUserUseCase extends UseCase<UserEntity, NoParams> {
  GetCurrentUserUseCase(this._repo);

  final AuthRepository _repo;

  @override
  Future<DataState<UserEntity>> call(NoParams params) => _repo.getCurrentUser();
}
