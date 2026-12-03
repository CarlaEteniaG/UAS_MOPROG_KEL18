import 'dart:convert';
import 'dart:io';

import 'package:cherinette/app_data.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> rejected(Future<dynamic> operation, String message) async {
  bool failed = false;
  try {
    await operation;
  } catch (_) {
    failed = true;
  }
  check(failed, message);
}

Future<void> main() async {
  String saved = '';
  bool diskFailure = false;
  final data = AppData(
    write: (state) async {
      if (diskFailure) throw StateError('Penyimpanan tidak tersedia');
      saved = jsonEncode(state);
    },
  );
  await data.signIn('google-A', 'Member A', 'a@example.test', '');
  await data.addItem(
    foodId: 1,
    name: 'Mochi',
    image: 'mochi.jpg',
    basePrice: 28000,
    quantity: 1,
  );
  await data.addItem(
    foodId: 1,
    name: 'Mochi',
    image: 'mochi.jpg',
    basePrice: 28000,
    quantity: 2,
    topping: true,
    note: 'Tanpa kacang',
  );
  check(
    data.cart.length == 2 && data.subtotal == 94000,
    'Kustomisasi berbeda harus terpisah',
  );
  final first = data.cart.first['lineId'] as String;
  final second = data.cart.last['lineId'] as String;
  await data.addItem(
    foodId: 1,
    name: 'Mochi',
    image: 'mochi.jpg',
    basePrice: 28000,
    quantity: 3,
    topping: true,
    note: 'Tanpa kacang',
    editId: first,
  );
  check(
    data.cart.first['quantity'] == 3 &&
        data.cart.last['lineId'] == second &&
        data.cart.last['quantity'] == 2,
    'Edit satu baris tidak boleh mengubah baris lain',
  );
  final restored = AppData();
  restored.restore(jsonDecode(saved) as Map);
  check(
    restored.cart.length == 2 &&
        restored.subtotal == 165000 &&
        restored.uid.isEmpty,
    'Restore keranjang tanpa memalsukan login Google',
  );
  await rejected(data.placeOrder(), 'Nomor meja wajib');
  await data.dining(number: '12');
  final order = await data.placeOrder();
  check(
    data.points == 0 && order['payStatus'] == 'UNPAID' && data.cart.isEmpty,
    'Pesanan belum dibayar tidak memberi poin',
  );
  await data.orderStatus(order['id'] as String, 'Diproses');
  check(data.points == 16, '165000 memberi 16 poin');
  await data.orderStatus(order['id'] as String, 'Diproses');
  await data.orderStatus(order['id'] as String, 'Selesai');
  check(
    data.points == 16,
    'Konfirmasi ulang dan selesai tidak menggandakan poin',
  );
  await rejected(
    data.orderStatus(order['id'] as String, 'Dibatalkan'),
    'Pesanan dibayar tidak dibatalkan lewat alur belum bayar',
  );
  // Menyiapkan saldo uji saja; aplikasi tidak menyediakan tombol tambah poin.
  data.accounts['google-A']['points'] = 1000;
  final voucher = await data.redeem();
  check(
    data.points == 0 && data.vouchers.length == 1,
    '1000 poin menjadi satu voucher',
  );
  await rejected(data.redeem(), 'Saldo poin tidak boleh negatif');
  await data.chooseVoucher(voucher);
  await data.addItem(
    foodId: 6,
    name: 'Minuman',
    image: 'drink.jpg',
    basePrice: 15000,
    quantity: 1,
  );
  check(
    data.discount == 15000 && data.total == 0,
    'Voucher dibatasi subtotal, total tidak negatif',
  );
  await data.dining(number: '8');
  final voucherOrder = await data.placeOrder();
  check(
    !data.vouchers.any((v) => v['id'] == voucher && v['usedBy'] == null),
    'Voucher harus terkunci saat pesanan dibuat',
  );
  await rejected(
    data.chooseVoucher(voucher),
    'Voucher tidak dapat digunakan dua kali',
  );
  await data.orderStatus(voucherOrder['id'] as String, 'Dibatalkan');
  await data.chooseVoucher(voucher);
  check(
    data.voucherAvailable,
    'Pembatalan pesanan belum bayar mengembalikan voucher',
  );
  await data.signIn('google-B', 'Member B', 'b@example.test', '');
  check(
    data.points == 0 &&
        data.vouchers.isEmpty &&
        data.myOrders.isEmpty &&
        data.selectedVoucher.isEmpty,
    'Akun baru tidak mendapat saldo/riwayat akun lain',
  );
  await rejected(
    data.chooseVoucher(voucher),
    'Akun lain tidak bisa memakai voucher A',
  );
  await data.signOut();
  await data.addItem(
    foodId: 2,
    name: 'Pesanan Guest',
    image: 'guest.jpg',
    basePrice: 100000,
    quantity: 1,
  );
  await data.dining(number: '3');
  final guest = await data.placeOrder();
  await data.orderStatus(guest['id'] as String, 'Diproses');
  check(
    guest['pointsAwarded'] == 0 && data.points == 0,
    'Guest tidak mendapat poin',
  );
  await data.signIn('google-A', 'Member A', 'a@example.test', '');
  final before = jsonEncode(data.toMap());
  diskFailure = true;
  await rejected(
    data.addItem(
      foodId: 1,
      name: 'Tidak tersimpan',
      image: '',
      basePrice: 28000,
      quantity: 2,
    ),
    'Gagal disk harus dilaporkan',
  );
  check(
    jsonEncode(data.toMap()) == before,
    'Gagal disk mengembalikan snapshot sebelum perubahan',
  );
  diskFailure = false;
  data.accounts['google-A']['points'] = 1000;
  final attempts = await Future.wait([
    data.redeem().then((_) => true, onError: (_) => false),
    data.redeem().then((_) => true, onError: (_) => false),
  ]);
  check(
    attempts.where((v) => v).length == 1 && data.points == 0,
    'Dua klik penukaran hanya menghabiskan saldo sekali',
  );
  await data.clearCart();
  await data.addItem(
    foodId: 1,
    name: 'Order 100k',
    image: '',
    basePrice: 100000,
    quantity: 1,
  );
  await data.dining(type: 'Delivery', destination: 'Alamat contoh');
  final basePoints = data.points;
  final paid = await data.placeOrder();
  check(paid['fee'] == 5000, 'Ongkir 5 persen');
  await data.signIn('google-B', 'Member B', 'b@example.test', '');
  await data.orderStatus(paid['id'] as String, 'Diproses');
  check(
    data.accounts['google-A']['points'] == basePoints + 10 && data.points == 0,
    'Poin masuk ke pemilik pesanan, bukan akun yang sedang aktif saat konfirmasi',
  );
  final savedBeforeFailure = jsonEncode(data.toMap());
  data.accounts['google-B']['points'] = 1000;
  final beforeRedeemFailure = jsonEncode(data.toMap());
  diskFailure = true;
  await rejected(data.redeem(), 'Penukaran yang gagal disimpan harus ditolak');
  check(
    jsonEncode(data.toMap()) == beforeRedeemFailure,
    'Gagal menyimpan voucher tidak memotong saldo',
  );
  diskFailure = false;
  check(savedBeforeFailure.isNotEmpty, 'Snapshot tetap tersedia');
  await data.settings(dark: true, scale: 1.3);
  final settings = AppData();
  settings.restore(jsonDecode(saved) as Map);
  check(settings.darkMode && settings.fontScale == 1.3, 'Pengaturan tersimpan');
  // Keranjang dan favorit setiap akun pulih tanpa bercampur setelah logout.
  await data.clearCart();
  await data.addItem(
    foodId: 4,
    name: 'Keranjang B',
    image: '',
    basePrice: 35000,
    quantity: 2,
  );
  await data.favorite(4);
  await data.dining(type: 'Dine In', number: '27', method: 'Pay at Cashier');
  await data.signOut();
  check(
    data.cart.isEmpty && !data.favorites.contains(4),
    'Guest tidak melihat keranjang/favorit B',
  );
  final afterRestart = AppData();
  afterRestart.restore(jsonDecode(saved) as Map);
  await afterRestart.signIn('google-B', 'Member B', 'b@example.test', '');
  check(
    afterRestart.cart.length == 1 &&
        afterRestart.cart.first['quantity'] == 2 &&
        afterRestart.favorites.contains(4) &&
        afterRestart.table == '27',
    'Keranjang dan favorit akun pulih setelah aplikasi ditutup',
  );
  final cashOrder = await afterRestart.placeOrder();
  check(
    cashOrder['payStatus'] == 'UNPAID' && afterRestart.points == 1000,
    'Bayar kasir tidak memberi poin sebelum lunas',
  );
  await afterRestart.orderStatus(cashOrder['id'] as String, 'Diproses');
  check(
    afterRestart.points == 1007,
    'Rp70.000 bayar kasir menghasilkan tujuh poin',
  );
  check(
    afterRestart.notifications.any(
      (n) => n['uid'] == 'google-B' && n['read'] == false,
    ),
    'Notifikasi pembayaran tersimpan untuk pemilik pesanan',
  );
  await afterRestart.readNotifications();
  check(
    afterRestart.notifications
        .where((n) => n['uid'] == 'google-B')
        .every((n) => n['read'] == true),
    'Status baca notifikasi tersimpan',
  );
  await afterRestart.signIn('google-A', 'Member A', 'a@example.test', '');
  check(
    afterRestart.cart.isEmpty && !afterRestart.favorites.contains(4),
    'Keranjang B tidak berpindah ke A',
  );
  stdout.writeln(
    'PASS: varian, edit, persistence, validasi meja, pending/paid, poin idempotent, voucher, pembatalan, isolasi akun, rollback, klik ganda, dan pengaturan.',
  );
}
