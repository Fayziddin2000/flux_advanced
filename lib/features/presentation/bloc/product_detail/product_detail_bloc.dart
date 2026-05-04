import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/resources/data_state.dart';
import '../../../../domain/entities/products/product_entity.dart';
import '../../../../domain/usecases/products/get_product_by_id_usecase.dart';

part 'product_detail_event.dart';
part 'product_detail_state.dart';

class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  ProductDetailBloc(this._getById) : super(const ProductDetailState()) {
    on<ProductDetailRequested>(_onLoad);
  }

  final GetProductByIdUseCase _getById;

  Future<void> _onLoad(
    ProductDetailRequested event,
    Emitter<ProductDetailState> emit,
  ) async {
    emit(state.copyWith(status: ProductDetailStatus.loading, clearError: true));
    final result = await _getById(event.id);
    switch (result) {
      case DataSuccess(:final data):
        emit(
          state.copyWith(status: ProductDetailStatus.success, product: data),
        );
      case DataFailure(:final message):
        emit(
          state.copyWith(
            status: ProductDetailStatus.failure,
            errorMessage: message,
          ),
        );
    }
  }
}
