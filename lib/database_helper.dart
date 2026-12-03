import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('cherinette.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onOpen: ensureAppTables,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        email TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        total_orders INTEGER DEFAULT 0,
        loyalty_points INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        email TEXT NOT NULL,
        food_id INTEGER NOT NULL,
        PRIMARY KEY (email, food_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE cart (
        email TEXT NOT NULL,
        food_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        note TEXT,
        extra_topping INTEGER DEFAULT 0,
        PRIMARY KEY (email, food_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL,
        order_number TEXT NOT NULL,
        order_type TEXT,
        location TEXT,
        payment_method TEXT,
        payment_status TEXT,
        delivery_status TEXT,
        subtotal INTEGER,
        fee INTEGER,
        discount INTEGER,
        total INTEGER,
        points INTEGER,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        food_id INTEGER NOT NULL,
        food_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price INTEGER NOT NULL,
        note TEXT,
        extra_topping INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        tag TEXT,
        created_at TEXT,
        is_read INTEGER DEFAULT 0
      )
    ''');
  }

  // =========================
  // USER
  // =========================

  Future<void> saveUser({
    required String email,
    required String name,
    int totalOrders = 0,
    int loyaltyPoints = 0,
  }) async {
    final db = await database;

    await db.insert('users', {
      'email': email,
      'name': name,
      'total_orders': totalOrders,
      'loyalty_points': loyaltyPoints,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, dynamic>?> getUser(String email) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return result.first;
  }

  Future<void> updateUser({
    required String email,
    required String name,
    required int totalOrders,
    required int loyaltyPoints,
  }) async {
    final db = await database;

    await db.insert('users', {
      'email': email,
      'name': name,
      'total_orders': totalOrders,
      'loyalty_points': loyaltyPoints,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // =========================
  // FAVORITES
  // =========================

  Future<void> addFavorite({required String email, required int foodId}) async {
    final db = await database;

    await db.insert('favorites', {
      'email': email,
      'food_id': foodId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> removeFavorite({
    required String email,
    required int foodId,
  }) async {
    final db = await database;

    await db.delete(
      'favorites',
      where: 'email = ? AND food_id = ?',
      whereArgs: [email, foodId],
    );
  }

  Future<List<int>> getFavorites(String email) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      columns: ['food_id'],
      where: 'email = ?',
      whereArgs: [email],
    );

    return result.map((row) => row['food_id'] as int).toList();
  }

  // =========================
  // ORDER HISTORY
  // =========================

  Future<int> saveOrder({
    required String email,
    required String orderNumber,
    required String orderType,
    required String location,
    required String paymentMethod,
    required String paymentStatus,
    required String deliveryStatus,
    required int subtotal,
    required int fee,
    required int discount,
    required int total,
    required int points,
    required List<Map<String, dynamic>> items,
  }) async {
    final db = await database;

    return await db.transaction((txn) async {
      final orderId = await txn.insert('orders', {
        'email': email,
        'order_number': orderNumber,
        'order_type': orderType,
        'location': location,
        'payment_method': paymentMethod,
        'payment_status': paymentStatus,
        'delivery_status': deliveryStatus,
        'subtotal': subtotal,
        'fee': fee,
        'discount': discount,
        'total': total,
        'points': points,
        'created_at': DateTime.now().toIso8601String(),
      });

      for (final item in items) {
        await txn.insert('order_items', {
          'order_id': orderId,
          'food_id': item['food_id'],
          'food_name': item['food_name'],
          'quantity': item['quantity'],
          'unit_price': item['unit_price'],
          'note': item['note'],
          'extra_topping': item['extra_topping'],
        });
      }

      return orderId;
    });
  }

  Future<List<Map<String, dynamic>>> getOrders(String email) async {
    final db = await database;

    return await db.query(
      'orders',
      where: 'email = ?',
      whereArgs: [email],
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getOrderItems(int orderId) async {
    final db = await database;

    return await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'id ASC',
    );
  }

  // Tabel tambahan mempertahankan enam tabel dari project awal.
  Future<void> ensureAppTables(Database db) async {
    await db.execute(
      'CREATE TABLE IF NOT EXISTS app_state (id INTEGER PRIMARY KEY, value TEXT NOT NULL)',
    );
    await db.execute('''CREATE TABLE IF NOT EXISTS cart_variants (
      email TEXT NOT NULL, line_id TEXT NOT NULL, food_id INTEGER NOT NULL,
      quantity INTEGER NOT NULL, unit_price INTEGER NOT NULL,
      note TEXT, extra_topping INTEGER NOT NULL,
      PRIMARY KEY (email, line_id))''');
    await db.execute('''CREATE TABLE IF NOT EXISTS vouchers (
      id TEXT PRIMARY KEY, email TEXT NOT NULL, amount INTEGER NOT NULL,
      used_by TEXT)''');
    await db.execute('''CREATE TABLE IF NOT EXISTS profile_details (
      email TEXT PRIMARY KEY, phone TEXT, birthday TEXT, photo TEXT)''');
    await db.execute(
      'CREATE TABLE IF NOT EXISTS app_settings (id INTEGER PRIMARY KEY, dark_mode INTEGER, font_scale REAL)',
    );
  }

  Future<Map<String, dynamic>?> readAppState() async {
    final db = await database;
    final rows = await db.query('app_state', where: 'id = ?', whereArgs: [1]);
    if (rows.isEmpty) {
      return null;
    }
    return jsonDecode(rows.first['value'] as String) as Map<String, dynamic>;
  }

  // Semua perubahan pesanan, saldo poin, voucher, dan keranjang harus berhasil
  // bersama. Jika salah satu gagal, SQLite membatalkan seluruh transaksi.
  // Rujukan: https://pub.dev/packages/sqflite#transactions
  Future<void> writeAppState(Map<String, dynamic> state) async {
    final db = await database;
    final snapshot = jsonDecode(jsonEncode(state)) as Map<String, dynamic>;
    await db.transaction((txn) async {
      await txn.insert('app_state', {
        'id': 1,
        'value': jsonEncode(snapshot),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('app_settings', {
        'id': 1,
        'dark_mode': snapshot['darkMode'] == true ? 1 : 0,
        'font_scale': snapshot['fontScale'],
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      final accounts = snapshot['accounts'] as Map;
      await txn.delete('vouchers');
      for (final entry in accounts.entries) {
        final member = entry.value as Map;
        final email = entry.key as String;
        final orderCount = (snapshot['orders'] as List)
            .where((o) => o['uid'] == email)
            .length;
        await txn.insert('users', {
          'email': email,
          'name': member['name'],
          'total_orders': orderCount,
          'loyalty_points': member['points'],
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        await txn.insert('profile_details', {
          'email': email,
          'phone': member['phone'],
          'birthday': member['birthday'],
          'photo': member['photo'],
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        for (final voucher in member['vouchers'] as List) {
          await txn.insert('vouchers', {
            'id': voucher['id'],
            'email': email,
            'amount': voucher['amount'],
            'used_by': voucher['usedBy'],
          });
        }
      }
      final baskets = Map<String, dynamic>.from(snapshot['baskets'] as Map);
      baskets[snapshot['cartOwner'] as String] = {
        'cart': snapshot['cart'],
        'favorites': snapshot['favorites'],
      };
      await txn.delete('favorites');
      await txn.delete('cart_variants');
      for (final entry in baskets.entries) {
        final basket = entry.value as Map;
        for (final food in basket['favorites'] as List? ?? []) {
          await txn.insert('favorites', {
            'email': entry.key,
            'food_id': food,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
        for (final line in basket['cart'] as List? ?? []) {
          await txn.insert('cart_variants', {
            'email': entry.key,
            'line_id': line['lineId'],
            'food_id': line['foodId'],
            'quantity': line['quantity'],
            'unit_price': line['price'],
            'note': line['note'],
            'extra_topping': line['topping'] == true ? 1 : 0,
          });
        }
      }
      for (final order in snapshot['orders'] as List) {
        final rows = await txn.query(
          'orders',
          columns: ['id'],
          where: 'email = ? AND order_number = ?',
          whereArgs: [order['uid'], order['id']],
          limit: 1,
        );
        final values = <String, Object?>{
          'email': order['uid'],
          'order_number': order['id'],
          'order_type': order['type'],
          'location': order['location'],
          'payment_method': order['payment'],
          'payment_status': order['payStatus'],
          'delivery_status': order['status'],
          'subtotal': order['subtotal'],
          'fee': order['fee'],
          'discount': order['discount'],
          'total': order['total'],
          'points': order['pointsAwarded'],
          'created_at': order['created'],
        };
        int orderId;
        if (rows.isEmpty) {
          orderId = await txn.insert('orders', values);
        } else {
          orderId = rows.first['id'] as int;
          await txn.update(
            'orders',
            values,
            where: 'id = ?',
            whereArgs: [orderId],
          );
          await txn.delete(
            'order_items',
            where: 'order_id = ?',
            whereArgs: [orderId],
          );
        }
        for (final line in order['items'] as List) {
          await txn.insert('order_items', {
            'order_id': orderId,
            'food_id': line['foodId'],
            'food_name': line['name'],
            'quantity': line['quantity'],
            'unit_price': line['price'],
            'note': line['note'],
            'extra_topping': line['topping'] == true ? 1 : 0,
          });
        }
      }
      await txn.delete('notifications');
      for (final n in snapshot['notifications'] as List? ?? []) {
        await txn.insert('notifications', {
          'email': n['uid'],
          'title': n['title'],
          'body': n['body'],
          'tag': 'ORDER',
          'created_at': n['created'],
          'is_read': n['read'] == true ? 1 : 0,
        });
      }
    });
  }
}
