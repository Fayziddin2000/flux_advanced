part of 'products_bloc.dart';

enum ProductsStatus { initial, loading, loadingMore, success, failure }

final class ProductsState extends Equatable {
  const ProductsState({
    this.status = ProductsStatus.initial,
    this.items = const [],
    this.errorMessage,
    this.hasReachedEnd = false,
  });

  final ProductsStatus status;
  final List<ProductEntity> items;
  final String? errorMessage;
  final bool hasReachedEnd;

  ProductsState copyWith({
    ProductsStatus? status,
    List<ProductEntity>? items,
    String? errorMessage,
    bool clearError = false,
    bool? hasReachedEnd,
  }) {
    return ProductsState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage, hasReachedEnd];
}
