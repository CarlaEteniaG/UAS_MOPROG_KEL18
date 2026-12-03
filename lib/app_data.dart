import 'dart:convert';
import 'dart:math' as math;

// Logika pesanan dipisah dari widget agar perhitungan dapat diuji langsung.
class AppData {
  AppData({this.write, this.changed});

  final Future<void> Function(Map<String, dynamic>)? write;
  void Function()? changed;
  List<Map<String, dynamic>> cart = [];
  List<Map<String, dynamic>> orders = [];
  Map<String, dynamic> accounts = {};
  List<int> favorites = [];
  List<Map<String, dynamic>> notifications = [];
  bool darkMode = false;
  double fontScale = 1.0;
  String uid = '';
  String cartOwner = '';
  Map<String, dynamic> baskets = {};
  String orderType = 'Dine In';
  String table = '';
  String address = '';
  String payment = 'QRIS';
  String promo = '';
  String selectedVoucher = '';
  int nextLine = 1;
  Future<void> _queue = Future.value();

  Map<String, dynamic>? get member =>
      uid.isEmpty ? null : accounts[uid] as Map<String, dynamic>?;
  int get points => member?['points'] as int? ?? 0;
  List<Map<String, dynamic>> get vouchers =>
      (member?['vouchers'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
  List<Map<String, dynamic>> get myOrders =>
      orders.where((e) => e['uid'] == uid).toList();
  int get totalItems => cart.fold(0, (sum, e) => sum + (e['quantity'] as int));
  int get subtotal => cart.fold(
    0,
    (sum, e) => sum + (e['quantity'] as int) * (e['price'] as int),
  );
  int get fee => orderType == 'Delivery' && totalItems > 0
      ? math.max(2000, subtotal * 5 ~/ 100)
      : 0;
  bool get voucherAvailable =>
      uid.isNotEmpty &&
      vouchers.any((v) => v['id'] == selectedVoucher && v['usedBy'] == null);
  int get discount {
    if (subtotal == 0) {
      return 0;
    }
    if (voucherAvailable) {
      return math.min(20000, subtotal);
    }
    if (promo == 'SWEET10') {
      return subtotal ~/ 10;
    }
    if (promo == 'FREEDELIV') {
      return fee;
    }
    if (promo == 'UNTAR5K' && subtotal >= 40000) {
      return 5000;
    }
    return 0;
  }

  int get total => math.max(0, subtotal + fee - discount);
  int get pointBasis => math.max(
    0,
    subtotal - (promo == 'FREEDELIV' && !voucherAvailable ? 0 : discount),
  );

  Map<String, dynamic> toMap() => {
    'schema': 2,
    'cartOwner': cartOwner,
    'baskets': baskets,
    'cart': cart,
    'orders': orders,
    'accounts': accounts,
    'favorites': favorites,
    'notifications': notifications,
    'darkMode': darkMode,
    'fontScale': fontScale,
    'orderType': orderType,
    'table': table,
    'address': address,
    'payment': payment,
    'promo': promo,
    'selectedVoucher': selectedVoucher,
    'nextLine': nextLine,
  };

  void restore(Map data) {
    cartOwner = data['cartOwner'] as String? ?? '';
    baskets = Map<String, dynamic>.from(data['baskets'] as Map? ?? {});
    cart = (data['cart'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    orders = (data['orders'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    accounts = Map<String, dynamic>.from(data['accounts'] as Map? ?? {});
    for (final key in accounts.keys.toList()) {
      accounts[key] = Map<String, dynamic>.from(accounts[key] as Map);
    }
    favorites = (data['favorites'] as List? ?? []).whereType<int>().toList();
    notifications = (data['notifications'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    darkMode = data['darkMode'] == true;
    fontScale = ((data['fontScale'] as num?)?.toDouble() ?? 1.0).clamp(
      0.9,
      1.3,
    );
    orderType = data['orderType'] as String? ?? 'Dine In';
    table = data['table'] as String? ?? '';
    address = data['address'] as String? ?? '';
    payment = data['payment'] as String? ?? 'QRIS';
    promo = data['promo'] as String? ?? '';
    selectedVoucher = data['selectedVoucher'] as String? ?? '';
    nextLine = data['nextLine'] as int? ?? 1;
  }

  // Satu transaksi SQLite menyimpan pesanan, poin, voucher, dan keranjang.
  // Antrean mencegah dua klik cepat menggunakan saldo/voucher yang sama.
  Future<T> update<T>(T Function() action) {
    final job = _queue.then((_) async {
      final backup = jsonDecode(jsonEncode(toMap())) as Map<String, dynamic>;
      final previousUid = uid;
      try {
        final result = action();
        if (write != null) {
          await write!(toMap());
        }
        changed?.call();
        return result;
      } catch (_) {
        restore(backup);
        uid = previousUid;
        changed?.call();
        rethrow;
      }
    });
    _queue = job.then<void>((_) {}, onError: (Object e, StackTrace s) {});
    return job;
  }

  Future<void> signIn(String id, String name, String email, String photo) =>
      update(() {
        if (id.isEmpty || email.isEmpty) {
          throw StateError('Identitas Google belum lengkap.');
        }
        accounts.putIfAbsent(
          id,
          () => <String, dynamic>{
            'name': name,
            'email': email,
            'photo': photo,
            'phone': '',
            'birthday': '',
            'points': 0,
            'vouchers': <Map<String, dynamic>>[],
          },
        );
        switchBasket(id);
        uid = id;
        member!['email'] = email;
        member!['photo'] = photo;
        selectedVoucher = '';
      });

  // Keranjang dan favorit terpisah untuk Guest dan setiap akun Google.
  void switchBasket(String owner) {
    if (owner == cartOwner) {
      return;
    }
    baskets[cartOwner] = jsonDecode(
      jsonEncode({
        'cart': cart,
        'favorites': favorites,
        'type': orderType,
        'table': table,
        'address': address,
        'payment': payment,
        'promo': promo,
      }),
    );
    final saved = baskets[owner] as Map? ?? {};
    cart = (saved['cart'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    favorites = (saved['favorites'] as List? ?? []).whereType<int>().toList();
    orderType = saved['type'] as String? ?? 'Dine In';
    table = saved['table'] as String? ?? '';
    address = saved['address'] as String? ?? '';
    payment = saved['payment'] as String? ?? 'QRIS';
    promo = saved['promo'] as String? ?? '';
    selectedVoucher = '';
    cartOwner = owner;
  }

  Future<void> useGuest() => update(() {
    switchBasket('');
    uid = '';
  });

  Future<void> signOut() => update(() {
    switchBasket('');
    uid = '';
    selectedVoucher = '';
  });
  Future<void> editProfile(String name, String phone, String birthday) =>
      update(() {
        if (member == null) {
          throw StateError('Masuk dengan Google terlebih dahulu.');
        }
        if (name.trim().isEmpty) {
          throw StateError('Nama tidak boleh kosong.');
        }
        member!['name'] = name.trim();
        member!['phone'] = phone.trim();
        member!['birthday'] = birthday;
      });
  Future<void> settings({bool? dark, double? scale}) => update(() {
    if (dark != null) {
      darkMode = dark;
    }
    if (scale != null) {
      fontScale = scale.clamp(0.9, 1.3);
    }
  });
  Future<void> favorite(int id) => update(() {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
  });

  Future<void> addItem({
    required int foodId,
    required String name,
    required String image,
    required int basePrice,
    required int quantity,
    bool topping = false,
    String note = '',
    String? editId,
  }) => update(() {
    if (quantity < 1 || basePrice < 0) {
      throw StateError('Jumlah atau harga tidak sesuai.');
    }
    final cleanNote = note.trim().isEmpty ? 'No notes' : note.trim();
    if (editId != null) {
      final index = cart.indexWhere((e) => e['lineId'] == editId);
      if (index < 0) {
        throw StateError('Pesanan sudah tidak ada di keranjang.');
      }
      cart[index] = {
        'lineId': editId,
        'foodId': foodId,
        'name': name,
        'image': image,
        'basePrice': basePrice,
        'price': basePrice + (topping ? 5000 : 0),
        'quantity': quantity,
        'topping': topping,
        'note': cleanNote,
      };
      return;
    }
    final index = cart.indexWhere(
      (e) =>
          e['foodId'] == foodId &&
          e['topping'] == topping &&
          e['note'] == cleanNote,
    );
    if (index >= 0) {
      cart[index]['quantity'] = (cart[index]['quantity'] as int) + quantity;
    } else {
      cart.add({
        'lineId': 'L${nextLine++}',
        'foodId': foodId,
        'name': name,
        'image': image,
        'basePrice': basePrice,
        'price': basePrice + (topping ? 5000 : 0),
        'quantity': quantity,
        'topping': topping,
        'note': cleanNote,
      });
    }
  });
  Future<void> quantity(String id, int amount) => update(() {
    final index = cart.indexWhere((e) => e['lineId'] == id);
    if (index < 0) {
      return;
    }
    if (amount <= 0) {
      cart.removeAt(index);
    } else {
      cart[index]['quantity'] = amount;
    }
  });
  Future<void> clearCart() => update(() {
    cart.clear();
    selectedVoucher = '';
  });
  Future<void> choosePromo(String code) => update(() {
    promo = code;
    selectedVoucher = '';
  });
  Future<bool> togglePromo(String code) => update(() {
    promo = promo == code ? '' : code;
    selectedVoucher = '';
    return promo == code;
  });
  Future<void> chooseVoucher(String id) => update(() {
    if (id.isNotEmpty &&
        !vouchers.any((v) => v['id'] == id && v['usedBy'] == null)) {
      throw StateError('Voucher tidak tersedia untuk akun ini.');
    }
    selectedVoucher = id;
    promo = '';
  });
  Future<void> dining({
    String? type,
    String? number,
    String? destination,
    String? method,
  }) => update(() {
    if (type != null) {
      orderType = type;
    }
    if (number != null) {
      table = number;
    }
    if (destination != null) {
      address = destination;
    }
    if (method != null) {
      payment = method;
    }
  });

  Future<String> redeem() => update(() {
    if (member == null) {
      throw StateError('Masuk dengan Google untuk menukar poin.');
    }
    if (points < 1000) {
      throw StateError('Penukaran membutuhkan 1.000 poin.');
    }
    final id = 'VC${DateTime.now().microsecondsSinceEpoch}';
    member!['points'] = points - 1000;
    (member!['vouchers'] as List).add({
      'id': id,
      'amount': 20000,
      'usedBy': null,
    });
    return id;
  });

  Future<Map<String, dynamic>> placeOrder() => update(() {
    if (cart.isEmpty) {
      throw StateError('Keranjang masih kosong.');
    }
    if (orderType == 'Dine In' &&
        !RegExp(r'^[1-9][0-9]{0,2}$').hasMatch(table.trim())) {
      throw StateError('MOHON ISI NOMOR MEJA YANG VALID (1–999).');
    }
    if (orderType == 'Delivery' && address.trim().isEmpty) {
      throw StateError('MOHON ISI ALAMAT PENGANTARAN.');
    }
    if (!['QRIS', 'Pay at Cashier', 'Bayar di Kasir'].contains(payment)) {
      throw StateError('Pilih metode pembayaran.');
    }
    if (selectedVoucher.isNotEmpty && !voucherAvailable) {
      throw StateError('Voucher sudah dipakai atau akun telah berubah.');
    }
    final id = 'CH${DateTime.now().microsecondsSinceEpoch}';
    final order = <String, dynamic>{
      'id': id,
      'created': DateTime.now().toIso8601String(),
      'uid': uid,
      'items': cart.map((e) => Map<String, dynamic>.from(e)).toList(),
      'subtotal': subtotal,
      'fee': fee,
      'discount': discount,
      'total': total,
      'pointBasis': pointBasis,
      'type': orderType,
      'location': orderType == 'Dine In'
          ? 'Table ${table.trim()}'
          : address.trim(),
      'payment': payment,
      'payStatus': 'UNPAID',
      'status': 'Menunggu pembayaran',
      'pointsAwarded': 0,
      'pointsProcessed': false,
      'voucherId': voucherAvailable ? selectedVoucher : '',
    };
    if (voucherAvailable) {
      final list = member!['vouchers'] as List;
      (list.firstWhere((v) => v['id'] == selectedVoucher) as Map)['usedBy'] =
          id;
    }
    orders.insert(0, order);
    notifications.insert(0, {
      'uid': uid,
      'title': 'Pesanan $id',
      'body': 'Menunggu konfirmasi pembayaran kasir.',
      'created': DateTime.now().toIso8601String(),
      'read': false,
    });
    cart.clear();
    promo = '';
    selectedVoucher = '';
    table = '';
    address = '';
    return Map<String, dynamic>.from(order);
  });

  Future<void> readNotifications() => update(() {
    for (final n in notifications) {
      if (n['uid'] == uid) {
        n['read'] = true;
      }
    }
  });

  Future<void> orderStatus(String id, String status) => update(() {
    final index = orders.indexWhere((e) => e['id'] == id);
    if (index < 0) {
      throw StateError('Pesanan tidak ditemukan.');
    }
    final order = orders[index];
    if (order['status'] == status) {
      return;
    } // konfirmasi ulang tidak menambah poin
    if (order['status'] == 'Menunggu pembayaran' && status == 'Diproses') {
      order['payStatus'] = 'PAID';
      final owner = order['uid'] as String;
      if (order['pointsProcessed'] != true) {
        final earned = (order['pointBasis'] as int) ~/ 10000;
        if (owner.isNotEmpty && accounts[owner] != null) {
          accounts[owner]['points'] =
              (accounts[owner]['points'] as int) + earned;
          order['pointsAwarded'] = earned;
        }
        order['pointsProcessed'] = true;
      }
    } else if (order['status'] == 'Diproses' && status == 'Selesai') {
      // Poin sudah diberikan saat kasir mengonfirmasi pembayaran.
    } else if (order['status'] == 'Menunggu pembayaran' &&
        status == 'Dibatalkan') {
      final owner = order['uid'] as String;
      if (owner.isNotEmpty &&
          accounts[owner] != null &&
          order['voucherId'] != '') {
        for (final v in accounts[owner]['vouchers'] as List) {
          if (v['id'] == order['voucherId'] && v['usedBy'] == id) {
            v['usedBy'] = null;
          }
        }
      }
    } else {
      throw StateError('Urutan status pesanan tidak sesuai.');
    }
    order['status'] = status;
    notifications.insert(0, {
      'uid': order['uid'],
      'title': 'Pesanan $id',
      'body': status == 'Diproses'
          ? 'Pembayaran diterima. +${order['pointsAwarded']} poin.'
          : status,
      'created': DateTime.now().toIso8601String(),
      'read': false,
    });
  });
}
