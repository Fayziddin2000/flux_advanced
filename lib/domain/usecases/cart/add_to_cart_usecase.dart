import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../entities/products/product_entity.dart';
import '../../repositories/cart_repository.dart';

class AddToCartUseCase extends UseCase<void, ProductEntity> {
  AddToCartUseCase(this._repo);

  final CartRepository _repo;

  @override
  Future<DataState<void>> call(ProductEntity product) =>
      _repo.addProduct(product);
}
