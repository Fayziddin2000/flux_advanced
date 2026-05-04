part of 'cart_bloc.dart';

enum CartStatus { initial, loading, success, failure }

final class CartState extends Equatable {
  const CartState({
    this.status = CartStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final CartStatus status;
  final List<CartItemEntity> items;
  final String? errorMessage;

  double get total => items.fold<double>(0, (acc, i) => acc + i.lineTotal);
  int get itemCount => items.fold<int>(0, (acc, i) => acc + i.quantity);

  CartState copyWith({
    CartStatus? status,
    List<CartItemEntity>? items,
    String? errorMessage,
  }) {
    return CartState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}
