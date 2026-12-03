import 'package:flutter_test/flutter_test.dart';

import '../lib/app_data.dart';

void main() {
  test('Promo dapat diaktifkan, dibatalkan, dan diganti', () async {
    final app = AppData();
    await app.addItem(
      foodId: 1,
      name: 'Mochi',
      image: 'mochi.jpg',
      basePrice: 40000,
      quantity: 1,
    );
    await app.dining(type: 'Delivery', destination: 'Untar');
    expect(app.fee, 2000);
    expect(app.total, 42000);

    expect(await app.togglePromo('FREEDELIV'), isTrue);
    expect(app.discount, app.fee);
    expect(app.total, 40000);
    expect(app.pointBasis, 40000);
    final restored = AppData()..restore(app.toMap());
    expect(restored.promo, 'FREEDELIV');
    expect(restored.total, 40000);

    expect(await app.togglePromo('FREEDELIV'), isFalse);
    expect(app.promo, isEmpty);
    expect(app.discount, 0);
    expect(app.total, 42000);

    expect(await app.togglePromo('SWEET10'), isTrue);
    expect(app.discount, 4000);
    expect(await app.togglePromo('UNTAR5K'), isTrue);
    expect(app.promo, 'UNTAR5K');
    expect(app.discount, 5000);
    expect(await app.togglePromo('UNTAR5K'), isFalse);
    expect(app.total, 42000);
  });

  test('Gagal menyimpan promo tidak mengubah status sebelumnya', () async {
    final app = AppData(write: (_) async => throw StateError('disk error'));
    await expectLater(app.togglePromo('SWEET10'), throwsStateError);
    expect(app.promo, isEmpty);
  });
}
