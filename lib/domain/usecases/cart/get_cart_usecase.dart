import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../entities/cart/cart_item_entity.dart';
import '../../repositories/cart_repository.dart';

class GetCartUseCase extends UseCase<List<CartItemEntity>, NoParams> {
  GetCartUseCase(this._repo);

  final CartRepository _repo;

  @override
  Future<DataState<List<CartItemEntity>>> call(NoParams params) =>
      _repo.getItems();
}
