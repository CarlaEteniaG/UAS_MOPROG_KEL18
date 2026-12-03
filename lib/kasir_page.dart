import 'package:flutter/material.dart';

import 'data.dart';
import 'komponen.dart';
import 'konfigurasi.dart';

class KasirPage extends StatefulWidget {
  const KasirPage({super.key});
  @override
  State<KasirPage> createState() => _KasirPageState();
}

class _KasirPageState extends State<KasirPage> {
  final pin = TextEditingController();
  bool unlocked = false;
  String message = '';
  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  Future<void> change(Map<String, dynamic> order, String status) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          status == 'Diproses'
              ? 'Pembayaran sudah diterima?'
              : 'Pesanan sudah selesai?',
        ),
        content: Text(
          '${order['id']}\n${formatRupiah(order['total'] as int)}\nPastikan sesuai bukti pembayaran pelanggan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Konfirmasi'),
          ),
        ],
      ),
    );
    if (yes != true) {
      return;
    }
    try {
      await app.orderStatus(order['id'] as String, status);
    } catch (error) {
      if (mounted) {
        setState(() {
          message = '$error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    return Scaffold(
      backgroundColor: pinkBackground,
      appBar: subAppBar(context),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          sectionTitle('Kasir', 'Pengelolaan pesanan pada perangkat restoran'),
          SizedBox(height: 20),
          if (!unlocked) ...[
            TextField(
              controller: pin,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'PIN kasir'),
            ),
            SizedBox(height: 16),
            pinkButton(
              text: 'Buka Mode Kasir',
              onPressed: () {
                setState(() {
                  unlocked = pin.text == cashierPin;
                  message = unlocked ? '' : 'PIN tidak sesuai.';
                });
              },
            ),
          ] else ...[
            if (app.orders.isEmpty)
              Text('Belum ada pesanan.', style: TextStyle(color: textSoft)),
            for (final order in app.orders)
              Container(
                padding: EdgeInsets.all(16),
                margin: EdgeInsets.only(bottom: 14),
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
                    Text(
                      '${order['location']} • ${order['payment']}',
                      style: TextStyle(color: textSoft),
                    ),
                    Text(
                      '${order['status']}',
                      style: TextStyle(color: roseMain),
                    ),
                    Text(
                      formatRupiah(order['total'] as int),
                      style: TextStyle(color: textDark, fontSize: 20),
                    ),
                    for (final item in order['items'] as List)
                      Text(
                        '${item['quantity']}x ${item['name']} • ${item['note']}',
                        style: TextStyle(color: textSoft),
                      ),
                    SizedBox(height: 12),
                    if (order['status'] == 'Menunggu pembayaran')
                      pinkButton(
                        text: 'Konfirmasi Pembayaran',
                        onPressed: () => change(order, 'Diproses'),
                      ),
                    if (order['status'] == 'Diproses')
                      pinkButton(
                        text: 'Pesanan Selesai',
                        onPressed: () => change(order, 'Selesai'),
                      ),
                  ],
                ),
              ),
          ],
          if (message.isNotEmpty)
            Text(message, style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }
}
