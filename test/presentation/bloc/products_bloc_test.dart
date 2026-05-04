import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flux_advanced/core/resources/data_state.dart';
import 'package:flux_advanced/domain/entities/products/product_entity.dart';
import 'package:flux_advanced/domain/usecases/products/get_products_usecase.dart';
import 'package:flux_advanced/features/presentation/bloc/products/products_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetProducts extends Mock implements GetProductsUseCase {}

const _sample = ProductEntity(
  id: 1,
  title: 'A',
  description: 'd',
  price: 10,
  discountPercentage: 0,
  rating: 4,
  thumbnail: 't',
  images: [],
  brand: 'b',
  category: 'c',
);

void main() {
  late _MockGetProducts uc;

  setUpAll(() => registerFallbackValue(const GetProductsParams()));

  setUp(() => uc = _MockGetProducts());

  blocTest<ProductsBloc, ProductsState>(
    'emits loading then success on initial load',
    build: () {
      when(() => uc(any())).thenAnswer(
        (_) async => const DataSuccess<List<ProductEntity>>([_sample]),
      );
      return ProductsBloc(uc);
    },
    act: (bloc) => bloc.add(const ProductsLoadRequested()),
    expect: () => [
      isA<ProductsState>().having(
        (s) => s.status,
        'status',
        ProductsStatus.loading,
      ),
      isA<ProductsState>()
          .having((s) => s.status, 'status', ProductsStatus.success)
          .having((s) => s.items.length, 'items', 1),
    ],
  );

  blocTest<ProductsBloc, ProductsState>(
    'emits loading then failure on error',
    build: () {
      when(() => uc(any())).thenAnswer(
        (_) async => const DataFailure<List<ProductEntity>>(message: 'oops'),
      );
      return ProductsBloc(uc);
    },
    act: (bloc) => bloc.add(const ProductsLoadRequested()),
    expect: () => [
      isA<ProductsState>().having(
        (s) => s.status,
        'status',
        ProductsStatus.loading,
      ),
      isA<ProductsState>()
          .having((s) => s.status, 'status', ProductsStatus.failure)
          .having((s) => s.errorMessage, 'errorMessage', 'oops'),
    ],
  );
}
