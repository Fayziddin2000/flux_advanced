part of 'product_detail_bloc.dart';

enum ProductDetailStatus { initial, loading, success, failure }

final class ProductDetailState extends Equatable {
  const ProductDetailState({
    this.status = ProductDetailStatus.initial,
    this.product,
    this.errorMessage,
  });

  final ProductDetailStatus status;
  final ProductEntity? product;
  final String? errorMessage;

  ProductDetailState copyWith({
    ProductDetailStatus? status,
    ProductEntity? product,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductDetailState(
      status: status ?? this.status,
      product: product ?? this.product,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, product, errorMessage];
}
