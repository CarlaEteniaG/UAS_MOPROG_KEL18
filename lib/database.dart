import 'package:flutter/material.dart';

import 'app_data.dart';
import 'database_helper.dart';
import 'katalog.dart';

final revision = ValueNotifier<int>(0);
final app = AppData(
  write: (data) => DatabaseHelper.instance.writeAppState(data),
  changed: () {
    revision.value++;
  },
);

Future<void> initializeDatabase() async {
  final helper = DatabaseHelper.instance;
  final saved = await helper.readAppState();
  if (saved != null) {
    app.restore(saved);
    return;
  }
  // Migrasi sekali dari SQLite versi repository awal. Tidak menghapus akun,
  // saldo, favorit, ataupun riwayat yang sudah pernah dibuat di perangkat ini.
  final db = await helper.database;
  for (final user in await db.query('users')) {
    final email = user['email'] as String;
    app.accounts[email] = <String, dynamic>{
      'name': user['name'],
      'email': email,
      'photo': '',
      'phone': '',
      'birthday': '',
      'points': user['loyalty_points'] as int? ?? 0,
      'vouchers': <Map<String, dynamic>>[],
    };
    final favorites = await helper.getFavorites(email);
    app.baskets[email] = {
      'favorites': favorites,
      'cart': <Map<String, dynamic>>[],
    };
  }
  for (final row in await db.query('cart')) {
    final email = row['email'] as String;
    final foodId = row['food_id'] as int;
    final matches = daftarMenu.where((food) => food['id'] == foodId);
    if (matches.isEmpty || (row['quantity'] as int) < 1) {
      continue;
    }
    final food = matches.first;
    final basket = app.baskets.putIfAbsent(
      email,
      () => <String, dynamic>{
        'favorites': <int>[],
        'cart': <Map<String, dynamic>>[],
      },
    ) as Map;
    (basket['cart'] as List).add({
      'lineId': 'L${app.nextLine++}',
      'foodId': foodId,
      'name': food['name'],
      'image': food['image'],
      'basePrice': food['price'],
      'price': (food['price'] as int) + (row['extra_topping'] == 1 ? 5000 : 0),
      'quantity': row['quantity'],
      'note': row['note'] ?? 'No notes',
      'topping': row['extra_topping'] == 1,
    });
  }
  for (final row in await db.query('orders', orderBy: 'id DESC')) {
    final items = <Map<String, dynamic>>[];
    for (final line in await helper.getOrderItems(row['id'] as int)) {
      final foodId = line['food_id'] as int;
      final food = daftarMenu.firstWhere(
        (f) => f['id'] == foodId,
        orElse: () => <String, dynamic>{
          'image': '',
          'price': line['unit_price'],
        },
      );
      items.add({
        'lineId': 'LEGACY${line['id']}',
        'foodId': foodId,
        'name': line['food_name'],
        'image': food['image'],
        'basePrice': food['price'],
        'price': line['unit_price'],
        'quantity': line['quantity'],
        'note': line['note'] ?? 'No notes',
        'topping': line['extra_topping'] == 1,
      });
    }
    final paid = row['payment_status'] == 'PAID';
    app.orders.add({
      'id': row['order_number'], 'uid': row['email'],
      'created': row['created_at'], 'items': items,
      'subtotal': row['subtotal'] ?? 0, 'fee': row['fee'] ?? 0,
      'discount': row['discount'] ?? 0, 'total': row['total'] ?? 0,
      'pointBasis': row['subtotal'] ?? 0,
      'type': row['order_type'], 'location': row['location'],
      'payment': row['payment_method'], 'payStatus': paid ? 'PAID' : 'UNPAID',
      'status': paid ? 'Diproses' : 'Menunggu pembayaran',
      'pointsAwarded': row['points'] ?? 0,
      // Versi lama sudah memberi poin, termasuk pada UNPAID. Jangan diberi lagi.
      'pointsProcessed': true, 'voucherId': '',
    });
  }
  for (final n in await db.query('notifications', orderBy: 'id DESC')) {
    app.notifications.add({
      'uid': n['email'],
      'title': n['title'],
      'body': n['body'],
      'created': n['created_at'],
      'read': n['is_read'] == 1,
    });
  }
  await helper.writeAppState(app.toMap());
}

class AppScope extends InheritedNotifier<ValueNotifier<int>> {
  AppScope({super.key, required super.child}) : super(notifier: revision);
  static void watch(BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<AppScope>();
  }
}
