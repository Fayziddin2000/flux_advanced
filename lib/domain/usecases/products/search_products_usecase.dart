import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../entities/products/product_entity.dart';
import '../../repositories/products_repository.dart';

class SearchProductsUseCase extends UseCase<List<ProductEntity>, String> {
  SearchProductsUseCase(this._repo);

  final ProductsRepository _repo;

  @override
  Future<DataState<List<ProductEntity>>> call(String query) =>
      _repo.searchProducts(query);
}
