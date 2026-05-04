import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/resources/data_state.dart';
import '../../../../domain/entities/products/product_entity.dart';
import '../../../../domain/usecases/products/get_products_usecase.dart';

part 'products_event.dart';
part 'products_state.dart';

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc(this._getProducts) : super(const ProductsState()) {
    on<ProductsLoadRequested>(_onLoad);
    on<ProductsRefreshRequested>(_onRefresh);
    on<ProductsLoadMoreRequested>(_onLoadMore);
  }

  static const int _pageSize = 20;

  final GetProductsUseCase _getProducts;

  Future<void> _onLoad(
    ProductsLoadRequested event,
    Emitter<ProductsState> emit,
  ) async {
    if (state.status == ProductsStatus.loading) return;
    emit(state.copyWith(status: ProductsStatus.loading, clearError: true));
    final result = await _getProducts(
      const GetProductsParams(limit: _pageSize),
    );
    _handleResult(result, emit, replace: true);
  }

  Future<void> _onRefresh(
    ProductsRefreshRequested event,
    Emitter<ProductsState> emit,
  ) async {
    final result = await _getProducts(
      const GetProductsParams(limit: _pageSize),
    );
    _handleResult(result, emit, replace: true);
  }

  Future<void> _onLoadMore(
    ProductsLoadMoreRequested event,
    Emitter<ProductsState> emit,
  ) async {
    if (state.status == ProductsStatus.loadingMore || state.hasReachedEnd) {
      return;
    }
    emit(state.copyWith(status: ProductsStatus.loadingMore));
    final result = await _getProducts(
      GetProductsParams(limit: _pageSize, skip: state.items.length),
    );
    _handleResult(result, emit, replace: false);
  }

  void _handleResult(
    DataState<List<ProductEntity>> result,
    Emitter<ProductsState> emit, {
    required bool replace,
  }) {
    switch (result) {
      case DataSuccess(:final data):
        emit(
          state.copyWith(
            status: ProductsStatus.success,
            items: replace ? data : [...state.items, ...data],
            hasReachedEnd: data.length < _pageSize,
            clearError: true,
          ),
        );
      case DataFailure(:final message):
        emit(
          state.copyWith(status: ProductsStatus.failure, errorMessage: message),
        );
    }
  }
}
