import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../repositories/cart_repository.dart';

class RemoveFromCartUseCase extends UseCase<void, int> {
  RemoveFromCartUseCase(this._repo);

  final CartRepository _repo;

  @override
  Future<DataState<void>> call(int productId) => _repo.removeProduct(productId);
}
