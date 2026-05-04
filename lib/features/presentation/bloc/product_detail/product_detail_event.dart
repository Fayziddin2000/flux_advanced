part of 'product_detail_bloc.dart';

sealed class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

final class ProductDetailRequested extends ProductDetailEvent {
  const ProductDetailRequested(this.id);
  final int id;
  @override
  List<Object?> get props => [id];
}
