import 'dart:async';

import '../../../core/network/safe_api_call.dart';
import '../../../core/resources/data_state.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../domain/entities/products/category_entity.dart';
import '../../../domain/entities/products/product_entity.dart';
import '../../../domain/repositories/products_repository.dart';
import '../data_sources/local/products_dao.dart';
import '../data_sources/remote/products_api_service.dart';
import '../models/products/category_model.dart';
import '../models/products/product_model.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  ProductsRepositoryImpl(this._api, this._dao, this._connectivity);

  final ProductsApiService _api;
  final ProductsDao _dao;
  final ConnectivityService _connectivity;

  @override
  Future<DataState<List<ProductEntity>>> getProducts({
    int limit = 30,
    int skip = 0,
  }) async {
    if (!_connectivity.isOnline) {
      return DataSuccess(await _dao.getAll(limit: limit, skip: skip));
    }

    final result = await safeApiCall(
      () => _api.getProducts(limit: limit, skip: skip),
      (json) => (json['products'] as List)
          .map(
            (e) => ProductModel.fromJson(e as Map<String, dynamic>).toEntity(),
          )
          .toList(),
    );

    if (result is DataSuccess<List<ProductEntity>>) {
      // Fire-and-forget cache update — don't fail the call if write fails.
      unawaited(_dao.upsertAll(result.data));
    }
    return result;
  }

  @override
  Future<DataState<ProductEntity>> getProductById(int id) async {
    if (!_connectivity.isOnline) {
      final cached = await _dao.getById(id);
      if (cached != null) return DataSuccess(cached);
      return const DataFailure(message: 'You are offline');
    }
    return safeApiCall(
      () => _api.getProductById(id),
      (json) => ProductModel.fromJson(json).toEntity(),
    );
  }

  @override
  Future<DataState<List<ProductEntity>>> searchProducts(String query) async {
    if (query.trim().isEmpty) return const DataSuccess([]);
    return safeApiCall(
      () => _api.searchProducts(query),
      (json) => (json['products'] as List)
          .map(
            (e) => ProductModel.fromJson(e as Map<String, dynamic>).toEntity(),
          )
          .toList(),
    );
  }

  @override
  Future<DataState<List<CategoryEntity>>> getCategories() {
    return safeApiCall(
      _api.getCategories,
      (json) => (json['data'] as List? ?? [])
          .map(
            (e) => CategoryModel.fromJson(e as Map<String, dynamic>).toEntity(),
          )
          .toList(),
    );
  }
}
