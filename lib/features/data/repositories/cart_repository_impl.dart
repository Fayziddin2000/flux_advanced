import '../../../core/resources/data_state.dart';
import '../../../domain/entities/cart/cart_item_entity.dart';
import '../../../domain/entities/products/product_entity.dart';
import '../../../domain/repositories/cart_repository.dart';
import '../data_sources/local/cart_dao.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._dao);

  final CartDao _dao;

  @override
  Future<DataState<List<CartItemEntity>>> getItems() async {
    try {
      return DataSuccess(await _dao.getAll());
    } catch (e) {
      return DataFailure(message: e.toString());
    }
  }

  @override
  Future<DataState<void>> addProduct(ProductEntity product) async {
    try {
      await _dao.addOrIncrement(product);
      return const DataSuccess(null);
    } catch (e) {
      return DataFailure(message: e.toString());
    }
  }

  @override
  Future<DataState<void>> updateQuantity(int productId, int quantity) async {
    try {
      await _dao.updateQuantity(productId, quantity);
      return const DataSuccess(null);
    } catch (e) {
      return DataFailure(message: e.toString());
    }
  }

  @override
  Future<DataState<void>> removeProduct(int productId) async {
    try {
      await _dao.remove(productId);
      return const DataSuccess(null);
    } catch (e) {
      return DataFailure(message: e.toString());
    }
  }

  @override
  Future<DataState<void>> clear() async {
    try {
      await _dao.clear();
      return const DataSuccess(null);
    } catch (e) {
      return DataFailure(message: e.toString());
    }
  }
}
