import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../domain/entities/products/product_entity.dart';

/// Cache layer for products. Used as a fallback when the device is
/// offline so the user always sees something even without network.
class ProductsDao {
  ProductsDao([AppDatabase? database])
    : _database = database ?? AppDatabase.instance;

  static const String _table = 'products_cache';

  final AppDatabase _database;

  Future<void> upsertAll(List<ProductEntity> products) async {
    final db = _database.db;
    final batch = db.batch();
    final cachedAt = DateTime.now().millisecondsSinceEpoch;
    for (final p in products) {
      batch.insert(
        _table,
        _toRow(p, cachedAt),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<ProductEntity>> getAll({int limit = 30, int skip = 0}) async {
    final rows = await _database.db.query(
      _table,
      orderBy: 'cached_at DESC',
      limit: limit,
      offset: skip,
    );
    return rows.map(_fromRow).toList();
  }

  Future<ProductEntity?> getById(int id) async {
    final rows = await _database.db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<void> clear() async {
    await _database.db.delete(_table);
  }

  Map<String, Object?> _toRow(ProductEntity p, int cachedAt) => {
    'id': p.id,
    'title': p.title,
    'description': p.description,
    'price': p.price,
    'discount_percentage': p.discountPercentage,
    'rating': p.rating,
    'thumbnail': p.thumbnail,
    'images': jsonEncode(p.images),
    'brand': p.brand,
    'category': p.category,
    'cached_at': cachedAt,
  };

  ProductEntity _fromRow(Map<String, Object?> row) => ProductEntity(
    id: row['id']! as int,
    title: row['title']! as String,
    description: row['description']! as String,
    price: (row['price']! as num).toDouble(),
    discountPercentage: (row['discount_percentage']! as num).toDouble(),
    rating: (row['rating']! as num).toDouble(),
    thumbnail: row['thumbnail']! as String,
    images: (jsonDecode(row['images']! as String) as List).cast<String>(),
    brand: row['brand']! as String,
    category: row['category']! as String,
  );
}
