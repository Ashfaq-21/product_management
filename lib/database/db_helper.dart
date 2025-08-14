import 'package:product_management/models/order.dart';
import 'package:product_management/models/product.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;

class DBHelper {
  static Future<Database> database() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      path.join(dbPath, 'products.db'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE products(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            barcode TEXT UNIQUE,
            name TEXT,
            mrp REAL,
            discount REAL,
            price REAL,
            category TEXT,
            status TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE orders(
            id TEXT PRIMARY KEY,
            status TEXT,
            total REAL,
            createdAt TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE order_items(
            orderId TEXT,
            barcode TEXT,
            quantity REAL,
            price REAL,
            FOREIGN KEY (orderId) REFERENCES orders(id),
            FOREIGN KEY (barcode) REFERENCES products(barcode)
          )
        ''');
        await db.execute('''
          CREATE TABLE categories(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT UNIQUE
          )
        ''');
        await db.execute('''
          CREATE TABLE discounts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            percent REAL UNIQUE
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE orders(
              id TEXT PRIMARY KEY,
              status TEXT,
              total REAL,
              createdAt TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE order_items(
              orderId TEXT,
              barcode TEXT,
              quantity REAL,
              price REAL,
              FOREIGN KEY (orderId) REFERENCES orders(id),
              FOREIGN KEY (barcode) REFERENCES products(barcode)
            )
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE categories(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT UNIQUE
            )
          ''');
          await db.execute('''
            CREATE TABLE discounts(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              percent REAL UNIQUE
            )
          ''');
        }
      },
      version: 3,
    );
  }

  static Future<void> insertProduct(Product product) async {
    final db = await database();
    await db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Product?> getProduct(String barcode) async {
    final db = await database();
    final result = await db.query(
      'products',
      where: 'barcode = ?',
      whereArgs: [barcode],
    );
    if (result.isNotEmpty) {
      return Product.fromMap(result.first);
    }
    return null;
  }

  static Future<void> updateProduct(Product product) async {
    final db = await database();
    await db.update(
      'products',
      product.toMap(),
      where: 'barcode = ?',
      whereArgs: [product.barcode],
    );
  }

  static Future<void> insertOrder(Order order) async {
    final db = await database();
    await db.insert(
      'orders',
      order.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    for (var item in order.items) {
      await db.insert(
        'order_items',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  static Future<List<Order>> getOrdersByStatus(String status) async {
    final db = await database();
    final orderMaps = await db.query(
      'orders',
      where: 'status = ?',
      whereArgs: [status],
    );
    List<Order> orders = [];
    for (var orderMap in orderMaps) {
      final items = await db.query(
        'order_items',
        where: 'orderId = ?',
        whereArgs: [orderMap['id']],
      );
      final orderItems = items.map((item) => OrderItem.fromMap(item)).toList();
      orders.add(Order.fromMap(orderMap, orderItems));
    }
    return orders;
  }

  static Future<Order?> getOrder(String id) async {
    final db = await database();
    final orderMaps = await db.query(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (orderMaps.isNotEmpty) {
      final items = await db.query(
        'order_items',
        where: 'orderId = ?',
        whereArgs: [id],
      );
      final orderItems = items.map((item) => OrderItem.fromMap(item)).toList();
      return Order.fromMap(orderMaps.first, orderItems);
    }
    return null;
  }

  static Future<void> updateOrderStatus(String orderId, String status) async {
    final db = await database();
    await db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  static Future<void> addOrderItem(OrderItem item) async {
    final db = await database();
    await db.insert(
      'order_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> updateOrderTotal(String orderId, double total) async {
    final db = await database();
    await db.update(
      'orders',
      {'total': total},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  // CATEGORY CRUD
  static Future<List<String>> getCategories() async {
    final db = await database();
    final result = await db.query('categories', orderBy: 'name ASC');
    return result.map((e) => e['name'] as String).toList();
  }

  static Future<void> addCategory(String name) async {
    final db = await database();
    await db.insert('categories', {'name': name}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static Future<void> deleteCategory(String name) async {
    final db = await database();
    await db.delete('categories', where: 'name = ?', whereArgs: [name]);
  }

  // DISCOUNT CRUD
  static Future<List<double>> getDiscounts() async {
    final db = await database();
    final result = await db.query('discounts', orderBy: 'percent ASC');
    return result.map((e) => e['percent'] as double).toList();
  }

  static Future<void> addDiscount(double percent) async {
    final db = await database();
    await db.insert('discounts', {'percent': percent}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static Future<void> deleteDiscount(double percent) async {
    final db = await database();
    await db.delete('discounts', where: 'percent = ?', whereArgs: [percent]);
  }
}