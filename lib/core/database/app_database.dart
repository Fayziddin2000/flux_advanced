import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Single sqflite database used for offline product cache and the cart.
class AppDatabase {
  AppDatabase._();

  static const String _name = 'flux_advanced.db';
  static const int _version = 1;

  Database? _db;

  Database get db {
    final database = _db;
    if (database == null) {
      throw StateError('AppDatabase.open() must be called before use');
    }
    return database;
  }

  static final AppDatabase instance = AppDatabase._();

  Future<void> open() async {
    if (_db != null) return;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, _name);
    _db = await openDatabase(path, version: _version, onCreate: _onCreate);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products_cache (
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        discount_percentage REAL NOT NULL,
        rating REAL NOT NULL,
        thumbnail TEXT NOT NULL,
        images TEXT NOT NULL,
        brand TEXT NOT NULL,
        category TEXT NOT NULL,
        cached_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cart_items (
        product_id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        thumbnail TEXT NOT NULL,
        unit_price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        added_at INTEGER NOT NULL
      )
    ''');
  }
}
