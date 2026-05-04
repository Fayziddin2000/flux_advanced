import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/resources/data_state.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../domain/entities/cart/cart_item_entity.dart';
import '../../../../domain/entities/products/product_entity.dart';
import '../../../../domain/usecases/cart/add_to_cart_usecase.dart';
import '../../../../domain/usecases/cart/clear_cart_usecase.dart';
import '../../../../domain/usecases/cart/get_cart_usecase.dart';
import '../../../../domain/usecases/cart/remove_from_cart_usecase.dart';
import '../../../../domain/usecases/cart/update_quantity_usecase.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc({
    required GetCartUseCase getCart,
    required AddToCartUseCase addToCart,
    required UpdateQuantityUseCase updateQuantity,
    required RemoveFromCartUseCase removeFromCart,
    required ClearCartUseCase clearCart,
  }) : _getCart = getCart,
       _add = addToCart,
       _updateQty = updateQuantity,
       _remove = removeFromCart,
       _clear = clearCart,
       super(const CartState()) {
    on<CartLoadRequested>(_onLoad);
    on<CartItemAdded>(_onAdd);
    on<CartQuantityUpdated>(_onUpdateQty);
    on<CartItemRemoved>(_onRemove);
    on<CartCleared>(_onClear);
  }

  final GetCartUseCase _getCart;
  final AddToCartUseCase _add;
  final UpdateQuantityUseCase _updateQty;
  final RemoveFromCartUseCase _remove;
  final ClearCartUseCase _clear;

  Future<void> _refresh(Emitter<CartState> emit) async {
    final result = await _getCart(const NoParams());
    if (result is DataSuccess<List<CartItemEntity>>) {
      emit(state.copyWith(status: CartStatus.success, items: result.data));
    } else if (result is DataFailure<List<CartItemEntity>>) {
      emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: result.message,
        ),
      );
    }
  }

  Future<void> _onLoad(CartLoadRequested event, Emitter<CartState> emit) async {
    emit(state.copyWith(status: CartStatus.loading));
    await _refresh(emit);
  }

  Future<void> _onAdd(CartItemAdded event, Emitter<CartState> emit) async {
    await _add(event.product);
    await _refresh(emit);
  }

  Future<void> _onUpdateQty(
    CartQuantityUpdated event,
    Emitter<CartState> emit,
  ) async {
    await _updateQty(
      UpdateQuantityParams(
        productId: event.productId,
        quantity: event.quantity,
      ),
    );
    await _refresh(emit);
  }

  Future<void> _onRemove(CartItemRemoved event, Emitter<CartState> emit) async {
    await _remove(event.productId);
    await _refresh(emit);
  }

  Future<void> _onClear(CartCleared event, Emitter<CartState> emit) async {
    await _clear(const NoParams());
    await _refresh(emit);
  }
}
