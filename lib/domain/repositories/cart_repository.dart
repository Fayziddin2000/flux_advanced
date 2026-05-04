import '../../core/resources/data_state.dart';
import '../entities/cart/cart_item_entity.dart';
import '../entities/products/product_entity.dart';

abstract class CartRepository {
  Future<DataState<List<CartItemEntity>>> getItems();
  Future<DataState<void>> addProduct(ProductEntity product);
  Future<DataState<void>> updateQuantity(int productId, int quantity);
  Future<DataState<void>> removeProduct(int productId);
  Future<DataState<void>> clear();
}
