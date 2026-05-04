import 'package:flutter_test/flutter_test.dart';
import 'package:flux_advanced/core/resources/data_state.dart';
import 'package:flux_advanced/core/services/connectivity_service.dart';
import 'package:flux_advanced/domain/entities/products/product_entity.dart';
import 'package:flux_advanced/features/data/data_sources/local/products_dao.dart';
import 'package:flux_advanced/features/data/data_sources/remote/products_api_service.dart';
import 'package:flux_advanced/features/data/repositories/products_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_helpers.dart';

class _MockApi extends Mock implements ProductsApiService {}

class _MockDao extends Mock implements ProductsDao {}

class _FakeConnectivity implements ConnectivityService {
  _FakeConnectivity({required this.online});

  final bool online;

  @override
  bool get isOnline => online;

  @override
  Future<void> init() async {}

  @override
  Stream<bool> get onStatusChanged => const Stream.empty();
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const ProductEntity(
        id: 0,
        title: '',
        description: '',
        price: 0,
        discountPercentage: 0,
        rating: 0,
        thumbnail: '',
        images: [],
        brand: '',
        category: '',
      ),
    );
  });

  test('online: hits API and caches', () async {
    final api = _MockApi();
    final dao = _MockDao();
    when(
      () => api.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    ).thenAnswer(
      (_) async => mockHttpResponse({
        'products': [
          {
            'id': 1,
            'title': 'A',
            'description': 'd',
            'price': 10,
            'discountPercentage': 0,
            'rating': 4.0,
            'thumbnail': 't',
            'images': <String>[],
            'brand': 'b',
            'category': 'c',
          },
        ],
      }),
    );
    when(() => dao.upsertAll(any())).thenAnswer((_) async {});

    final repo = ProductsRepositoryImpl(
      api,
      dao,
      _FakeConnectivity(online: true),
    );
    final result = await repo.getProducts();

    expect(result, isA<DataSuccess<List<ProductEntity>>>());
    // Allow the unawaited cache write to settle
    await Future<void>.delayed(Duration.zero);
    verify(() => dao.upsertAll(any())).called(1);
  });

  test('offline: returns cached products', () async {
    final api = _MockApi();
    final dao = _MockDao();
    when(
      () => dao.getAll(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    ).thenAnswer(
      (_) async => const [
        ProductEntity(
          id: 1,
          title: 'cached',
          description: 'd',
          price: 5,
          discountPercentage: 0,
          rating: 4,
          thumbnail: 't',
          images: [],
          brand: 'b',
          category: 'c',
        ),
      ],
    );

    final repo = ProductsRepositoryImpl(
      api,
      dao,
      _FakeConnectivity(online: false),
    );
    final result = await repo.getProducts();

    expect(result, isA<DataSuccess<List<ProductEntity>>>());
    expect(
      (result as DataSuccess<List<ProductEntity>>).data.first.title,
      'cached',
    );
    verifyNever(
      () => api.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    );
  });
}
