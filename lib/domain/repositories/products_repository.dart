import '../../core/resources/data_state.dart';
import '../entities/products/category_entity.dart';
import '../entities/products/product_entity.dart';

abstract class ProductsRepository {
  /// Returns products. When offline, falls back to the sqflite cache.
  Future<DataState<List<ProductEntity>>> getProducts({
    int limit = 30,
    int skip = 0,
  });

  Future<DataState<ProductEntity>> getProductById(int id);

  Future<DataState<List<ProductEntity>>> searchProducts(String query);

  Future<DataState<List<CategoryEntity>>> getCategories();
}
