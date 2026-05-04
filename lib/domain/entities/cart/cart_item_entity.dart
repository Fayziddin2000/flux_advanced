import 'package:equatable/equatable.dart';

class CartItemEntity extends Equatable {
  const CartItemEntity({
    required this.productId,
    required this.title,
    required this.thumbnail,
    required this.unitPrice,
    required this.quantity,
  });

  final int productId;
  final String title;
  final String thumbnail;
  final double unitPrice;
  final int quantity;

  double get lineTotal => unitPrice * quantity;

  CartItemEntity copyWith({int? quantity}) => CartItemEntity(
    productId: productId,
    title: title,
    thumbnail: thumbnail,
    unitPrice: unitPrice,
    quantity: quantity ?? this.quantity,
  );

  @override
  List<Object?> get props => [productId, title, thumbnail, unitPrice, quantity];
}
