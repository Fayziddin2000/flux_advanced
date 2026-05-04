import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../entities/products/product_entity.dart';
import '../../repositories/products_repository.dart';

class GetProductByIdUseCase extends UseCase<ProductEntity, int> {
  GetProductByIdUseCase(this._repo);

  final ProductsRepository _repo;

  @override
  Future<DataState<ProductEntity>> call(int id) => _repo.getProductById(id);
}
