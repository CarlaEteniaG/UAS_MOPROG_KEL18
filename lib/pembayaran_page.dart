import 'package:flutter/material.dart';

import 'data.dart';
import 'komponen.dart';
import 'riwayat_page.dart';

class PembayaranPage extends StatefulWidget {
  const PembayaranPage({super.key});
  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  bool saving = false;
  String? placedId;
  String errorText = '';

  Future<void> confirmPayment() async {
    if (saving || placedId != null) {
      return;
    }
    setState(() {
      saving = true;
      errorText = '';
    });
    try {
      final order = await app.placeOrder();
      lastCreatedOrder = order;
      if (mounted) {
        setState(() {
          placedId = order['id'] as String;
          saving = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          errorText = error.toString().replaceFirst('Bad state: ', '');
          saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    Map<String, dynamic>? placed;
    for (final order in app.orders) {
      if (order['id'] == placedId) {
        placed = order;
      }
    }
    return Scaffold(
      backgroundColor: pinkBackground,
      appBar: subAppBar(context),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Container(
                padding: EdgeInsets.all(24),
                decoration: cardBox(),
                child: Column(
                  children: [
                    if (placed != null) ...[
                      Icon(Icons.receipt_long, color: roseMain, size: 64),
                      SizedBox(height: 16),
                      Text(
                        'Pesanan Tersimpan',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      SizedBox(height: 12),
                      SelectableText(
                        '${placed['id']}',
                        style: TextStyle(
                          color: roseMain,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${placed['status']}',
                        style: TextStyle(color: textDark),
                      ),
                      SizedBox(height: 14),
                      priceRow(
                        'Total',
                        formatRupiah(placed['total'] as int),
                        big: true,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Tunjukkan nomor pesanan kepada kasir. Poin diberikan setelah pembayaran dikonfirmasi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: textSoft),
                      ),
                      SizedBox(height: 18),
                      pinkButton(
                        text: 'Riwayat Pesanan',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RiwayatPage(),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 12),
                      pinkButton(
                        text: 'Kembali ke Home',
                        outlined: true,
                        onPressed: () => goToTab(context, 0),
                      ),
                    ] else ...[
                      Text(
                        paymentMethod == 'QRIS'
                            ? 'Pembayaran QRIS'
                            : 'Bayar di Kasir',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      SizedBox(height: 14),
                      if (paymentMethod == 'QRIS')
                        SizedBox(
                          width: 220,
                          height: 220,
                          child: Image.asset(
                            'assets/images/qris_restoran.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  decoration: BoxDecoration(
                                    color: pinkSoft,
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.point_of_sale,
                                        size: 64,
                                        color: roseMain,
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'QRIS tersedia di kasir',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: textDark),
                                      ),
                                    ],
                                  ),
                                ),
                          ),
                        )
                      else
                        Icon(Icons.point_of_sale, size: 76, color: roseMain),
                      SizedBox(height: 20),
                      priceRow('Type', orderType),
                      priceRow(
                        orderType == 'Dine In' ? 'Table' : 'Address',
                        orderType == 'Dine In' ? tableInput : deliveryAddress,
                      ),
                      priceRow(
                        'Total Pembayaran',
                        formatRupiah(app.total),
                        big: true,
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Simpan pesanan, lalu selesaikan pembayaran di kasir.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: textSoft),
                      ),
                      SizedBox(height: 18),
                      pinkButton(
                        text: saving ? 'Menyimpan...' : 'Simpan Pesanan',
                        onPressed: confirmPayment,
                      ),
                      if (errorText.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Text(
                            errorText,
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
