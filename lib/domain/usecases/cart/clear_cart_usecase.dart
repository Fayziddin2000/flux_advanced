import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../repositories/cart_repository.dart';

class ClearCartUseCase extends UseCase<void, NoParams> {
  ClearCartUseCase(this._repo);

  final CartRepository _repo;

  @override
  Future<DataState<void>> call(NoParams params) => _repo.clear();
}
