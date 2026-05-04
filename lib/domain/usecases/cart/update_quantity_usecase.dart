import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../repositories/cart_repository.dart';

class UpdateQuantityParams {
  const UpdateQuantityParams({required this.productId, required this.quantity});

  final int productId;
  final int quantity;
}

class UpdateQuantityUseCase extends UseCase<void, UpdateQuantityParams> {
  UpdateQuantityUseCase(this._repo);

  final CartRepository _repo;

  @override
  Future<DataState<void>> call(UpdateQuantityParams params) =>
      _repo.updateQuantity(params.productId, params.quantity);
}
