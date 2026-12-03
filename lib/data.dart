import 'dart:async';

import 'package:flutter/material.dart';

import 'database.dart';
import 'katalog.dart';
export 'database.dart';

const String appName = 'Cherinette';
const String brandFont = 'GreatVibes';
const Color roseMain = Color(0xFFD6638C);
const Color successGreen = Color(0xFF3DBE7A);
Color get pinkBackground => app.darkMode ? Color(0xFF19141A) : Colors.white;
Color get surfaceColor => app.darkMode ? Color(0xFF29212A) : Colors.white;
Color get pinkSoft => app.darkMode ? Color(0xFF3B2935) : Color(0xFFFDE4EC);
Color get pinkPastel => app.darkMode ? Color(0xFF583746) : Color(0xFFF8BBD0);
Color get roseDark => app.darkMode ? Color(0xFFFFB3CF) : Color(0xFF8E3B5A);
Color get textDark => app.darkMode ? Color(0xFFFCEAF2) : Color(0xFF4A2C3A);
Color get textSoft => app.darkMode ? Color(0xFFC8B0BF) : Color(0xFF9A8591);
Color get shadowPink => app.darkMode ? Colors.black26 : Color(0x26D6638C);

TextStyle brandStyle(double size, Color color) =>
    TextStyle(fontFamily: brandFont, fontSize: size, color: color, height: 1.1);

String saveError = '';
void saveQuietly(Future<void> operation) {
  unawaited(
    operation.catchError((Object error) {
      saveError = error.toString();
      revision.value++;
    }),
  );
}

int selectedFood = 1;
String get orderType => app.orderType;
set orderType(String v) => saveQuietly(app.dining(type: v));
String get tableInput => app.table;
set tableInput(String v) => saveQuietly(app.dining(number: v));
String get deliveryAddress => app.address;
set deliveryAddress(String v) => saveQuietly(app.dining(destination: v));
String get paymentMethod => app.payment;
set paymentMethod(String v) => saveQuietly(app.dining(method: v));
String get activePromoCode => app.promo;
set activePromoCode(String v) => saveQuietly(app.choosePromo(v));
String get userName => app.member?['name'] as String? ?? 'Guest';
int get totalOrders => app.myOrders.length;
int get loyaltyPoints => app.points;

Map<String, dynamic> foodOf(int id) =>
    daftarMenu.firstWhere((e) => e['id'] == id);
String foodNameOf(int id) => foodOf(id)['name'] as String;
String foodDescriptionOf(int id) => foodOf(id)['description'] as String;
String foodImageOf(int id) => foodOf(id)['image'] as String;
String foodCategoryOf(int id) => foodOf(id)['category'] as String;
String foodCountryOf(int id) => foodOf(id)['country'] as String;
int foodPriceOf(int id) => foodOf(id)['price'] as int;
bool isFavorite(int id) => app.favorites.contains(id);
Future<void> toggleFavorite(int id) => app.favorite(id);
int favoriteCount() => app.favorites.length;
int qtyOf(int id) => app.cart
    .where((e) => e['foodId'] == id)
    .fold(0, (s, e) => s + (e['quantity'] as int));
List<Map<String, dynamic>> cartFor(int id) =>
    app.cart.where((e) => e['foodId'] == id).toList();
int totalItems() => app.totalItems;
int subtotalPrice() => app.subtotal;
int deliveryFee() => app.fee;
int promoDiscount() => app.discount;
Future<void> clearCart() => app.clearCart();
Future<void> quickAddFood(int id) => addToCart(id, false, 1, '');
Future<void> addToCart(
  int id,
  bool topping,
  int qty,
  String note, {
  String? editId,
}) => app.addItem(
  foodId: id,
  name: foodNameOf(id),
  image: foodImageOf(id),
  basePrice: foodPriceOf(id),
  quantity: qty,
  topping: topping,
  note: note,
  editId: editId,
);
String orderItemsText() =>
    app.cart.map((e) => '${e['quantity']}x ${e['name']}').join('\n');

Map<String, dynamic>? lastCreatedOrder;
Map<String, dynamic> get _last {
  if (lastCreatedOrder != null) {
    for (final order in app.orders) {
      if (order['id'] == lastCreatedOrder!['id'] && order['uid'] == app.uid) {
        return order;
      }
    }
  }
  return app.myOrders.isEmpty ? {} : app.myOrders.first;
}

String get lastOrderNumber => _last['id'] as String? ?? '';
String get lastOrderItems => (_last['items'] as List? ?? [])
    .map(
      (e) =>
          '${e['quantity']}x ${e['name']}${e['topping'] == true ? ' (+Cream)' : ''}',
    )
    .join('\n');
int get lastOrderSubtotal => _last['subtotal'] as int? ?? 0;
int get lastOrderFee => _last['fee'] as int? ?? 0;
int get lastOrderDiscount => _last['discount'] as int? ?? 0;
int get lastOrderTotal => _last['total'] as int? ?? 0;
String get lastOrderType => _last['type'] as String? ?? '';
String get lastOrderLocation => _last['location'] as String? ?? '';
String get lastOrderPayment => _last['payment'] as String? ?? '';
String get lastOrderPayStatus => _last['payStatus'] as String? ?? 'UNPAID';
String get lastOrderDeliveryStatus => _last['status'] as String? ?? '';
int get lastOrderPoints => _last['pointsAwarded'] as int? ?? 0;
Future<void> confirmOrder() async {
  lastCreatedOrder = await app.placeOrder();
}

String memberLevel() {
  if (loyaltyPoints >= 1000) {
    return 'Rose Gold Member';
  }
  if (loyaltyPoints >= 500) {
    return 'Blossom Member';
  }
  return app.uid.isEmpty ? 'Guest' : 'Cherry Member';
}

int get unreadNotifCount => app.notifications
    .where((n) => n['uid'] == app.uid && n['read'] != true)
    .length;

String formatRupiah(int harga) {
  String angka = harga.toString();
  String hasil = '';
  for (int i = 0; i < angka.length; i++) {
    if (i > 0 && (angka.length - i) % 3 == 0) {
      hasil = '$hasil.';
    }
    hasil = '$hasil${angka[i]}';
  }
  return 'Rp $hasil';
}
