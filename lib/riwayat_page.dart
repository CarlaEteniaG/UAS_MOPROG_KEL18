import 'package:flutter/material.dart';

import 'data.dart';
import 'komponen.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});
  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    return Scaffold(
      backgroundColor: pinkBackground,
      appBar: subAppBar(context),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          sectionTitle(
            'Riwayat Pesanan',
            app.uid.isEmpty
                ? 'Pesanan sebagai Guest pada perangkat ini'
                : 'Pesanan akunmu pada perangkat ini',
          ),
          SizedBox(height: 16),
          if (app.myOrders.isEmpty)
            Text('Belum ada pesanan.', style: TextStyle(color: textSoft)),
          for (final order in app.myOrders)
            Container(
              padding: EdgeInsets.all(16),
              margin: EdgeInsets.only(bottom: 16),
              decoration: cardBox(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${order['id']}',
                    style: TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '${order['created']}'
                        .replaceFirst('T', ' ')
                        .split('.')
                        .first,
                    style: TextStyle(color: textSoft),
                  ),
                  Text(
                    '${order['status']} • ${order['payStatus']}',
                    style: TextStyle(
                      color: roseMain,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${order['type']} • ${order['location']}',
                    style: TextStyle(color: textSoft),
                  ),
                  Divider(),
                  for (final line in order['items'] as List)
                    orderLine(
                      name: line['name'] as String,
                      variant: line['topping'] == true
                          ? '+ Extra Sweet Cream'
                          : 'Original',
                      quantity: line['quantity'] as int,
                      price: line['price'] as int,
                      note: line['note'] as String,
                    ),
                  priceRow(
                    'Total',
                    formatRupiah(order['total'] as int),
                    big: true,
                  ),
                  Text(
                    '+${order['pointsAwarded']} poin',
                    style: TextStyle(color: roseMain),
                  ),
                  if (order['status'] == 'Menunggu pembayaran')
                    TextButton(
                      onPressed: () async {
                        final yes = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('Batalkan pesanan?'),
                            content: Text(
                              'Pesanan yang belum dibayar akan dibatalkan dan voucher dikembalikan.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text('Kembali'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text('Batalkan'),
                              ),
                            ],
                          ),
                        );
                        if (yes == true) {
                          await app.orderStatus(
                            order['id'] as String,
                            'Dibatalkan',
                          );
                        }
                      },
                      child: Text(
                        'Batalkan pesanan',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
