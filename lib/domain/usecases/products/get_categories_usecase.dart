import '../../../core/resources/data_state.dart';
import '../../../core/usecase/usecase.dart';
import '../../entities/products/category_entity.dart';
import '../../repositories/products_repository.dart';

class GetCategoriesUseCase extends UseCase<List<CategoryEntity>, NoParams> {
  GetCategoriesUseCase(this._repo);

  final ProductsRepository _repo;

  @override
  Future<DataState<List<CategoryEntity>>> call(NoParams params) =>
      _repo.getCategories();
}
