import 'package:flutter_test/flutter_test.dart';

import '../tool/verify_business.dart' as business;

void main() {
  test(
    'Pesanan, persistence, poin dan voucher mengikuti aturan bisnis',
    business.main,
  );
}
