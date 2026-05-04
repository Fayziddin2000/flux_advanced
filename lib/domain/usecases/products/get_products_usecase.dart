import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../entities/products/product_entity.dart';
import '../../repositories/products_repository.dart';

class GetProductsParams {
  const GetProductsParams({this.limit = 30, this.skip = 0});

  final int limit;
  final int skip;
}

class GetProductsUseCase
    extends UseCase<List<ProductEntity>, GetProductsParams> {
  GetProductsUseCase(this._repo);

  final ProductsRepository _repo;

  @override
  Future<DataState<List<ProductEntity>>> call(GetProductsParams params) =>
      _repo.getProducts(limit: params.limit, skip: params.skip);
}
