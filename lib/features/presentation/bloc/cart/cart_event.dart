part of 'cart_bloc.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

final class CartLoadRequested extends CartEvent {
  const CartLoadRequested();
}

final class CartItemAdded extends CartEvent {
  const CartItemAdded(this.product);
  final ProductEntity product;
  @override
  List<Object?> get props => [product];
}

final class CartQuantityUpdated extends CartEvent {
  const CartQuantityUpdated(this.productId, this.quantity);
  final int productId;
  final int quantity;
  @override
  List<Object?> get props => [productId, quantity];
}

final class CartItemRemoved extends CartEvent {
  const CartItemRemoved(this.productId);
  final int productId;
  @override
  List<Object?> get props => [productId];
}

final class CartCleared extends CartEvent {
  const CartCleared();
}
