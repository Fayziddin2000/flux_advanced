import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../domain/entities/cart/cart_item_entity.dart';
import '../../../../domain/entities/products/product_entity.dart';

class CartDao {
  CartDao([AppDatabase? database])
    : _database = database ?? AppDatabase.instance;

  static const String _table = 'cart_items';

  final AppDatabase _database;

  Future<List<CartItemEntity>> getAll() async {
    final rows = await _database.db.query(_table, orderBy: 'added_at DESC');
    return rows.map(_fromRow).toList();
  }

  Future<void> addOrIncrement(ProductEntity product) async {
    final db = _database.db;
    final existing = await db.query(
      _table,
      where: 'product_id = ?',
      whereArgs: [product.id],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      final qty = (existing.first['quantity']! as int) + 1;
      await db.update(
        _table,
        {'quantity': qty},
        where: 'product_id = ?',
        whereArgs: [product.id],
      );
    } else {
      await db.insert(_table, {
        'product_id': product.id,
        'title': product.title,
        'thumbnail': product.thumbnail,
        'unit_price': product.discountedPrice,
        'quantity': 1,
        'added_at': DateTime.now().millisecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> updateQuantity(int productId, int quantity) async {
    if (quantity <= 0) {
      await remove(productId);
      return;
    }
    await _database.db.update(
      _table,
      {'quantity': quantity},
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  Future<void> remove(int productId) async {
    await _database.db.delete(
      _table,
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  Future<void> clear() async {
    await _database.db.delete(_table);
  }

  CartItemEntity _fromRow(Map<String, Object?> row) => CartItemEntity(
    productId: row['product_id']! as int,
    title: row['title']! as String,
    thumbnail: row['thumbnail']! as String,
    unitPrice: (row['unit_price']! as num).toDouble(),
    quantity: row['quantity']! as int,
  );
}
