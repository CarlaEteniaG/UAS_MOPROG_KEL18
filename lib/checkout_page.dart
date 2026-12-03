import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data.dart';
import 'komponen.dart';
import 'notifikasi.dart';
import 'pembayaran_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool showLocationError = false;

  Widget orderTypeOption(String type, String subtitle, IconData icon) {
    final bool selected = orderType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            orderType = type;
            showLocationError = false;
          });
        },
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? pinkSoft : surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? roseMain : pinkPastel,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: roseMain, size: 28),
              SizedBox(height: 6),
              Text(
                type,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: selected ? roseDark : textDark,
                ),
              ),
              SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: textSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget paymentTile(
    String method,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final bool selected = paymentMethod == method;

    return GestureDetector(
      onTap: () {
        setState(() {
          paymentMethod = selected ? '' : method;
        });
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        margin: EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? pinkSoft : surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? roseMain : pinkPastel, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: pinkSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: roseMain),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: textSoft),
                  ),
                ],
              ),
            ),
            RadioGroup<String>(
              groupValue: paymentMethod.isEmpty ? null : paymentMethod,
              onChanged: (value) {
                paymentMethod = value ?? '';
              },
              child: Radio<String>(
                value: method,
                toggleable: true,
                activeColor: roseMain,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget diningOptionCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dining Option',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          Text(
            'Select Dine In or Delivery.',
            style: TextStyle(fontSize: 13, color: textSoft),
          ),
          SizedBox(height: 14),
          Row(
            children: [
              orderTypeOption(
                'Dine In',
                'Free service fee',
                Icons.table_restaurant_rounded,
              ),
              SizedBox(width: 12),
              orderTypeOption(
                'Delivery',
                '+5% delivery fee',
                Icons.delivery_dining_rounded,
              ),
            ],
          ),
          SizedBox(height: 18),
          if (orderType == 'Dine In') ...[
            Text(
              'Table Number',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
            SizedBox(height: 8),
            TextFormField(
              key: ValueKey('table-input'),
              initialValue: tableInput,
              maxLength: 3,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              keyboardType: TextInputType.number,
              onChanged: (value) {
                setState(() {
                  tableInput = value;
                  showLocationError = false;
                });
              },
              decoration: InputDecoration(
                hintText: 'Enter your table number (e.g. 12)',
                hintStyle: TextStyle(color: textSoft),
                prefixIcon: Icon(Icons.tag_rounded, color: roseMain),
                filled: true,
                fillColor: surfaceColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: pinkPastel, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: pinkPastel, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: roseMain, width: 2),
                ),
              ),
            ),
          ] else ...[
            Text(
              'Delivery Address / Room',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
            SizedBox(height: 8),
            TextFormField(
              key: ValueKey('delivery-input'),
              initialValue: deliveryAddress,
              maxLines: 2,
              onChanged: (value) {
                setState(() {
                  deliveryAddress = value;
                  showLocationError = false;
                });
              },
              decoration: InputDecoration(
                hintText:
                    'e.g. Gedung Utama Untar 1 Lt. 3, or Jl. Tanjung Duren...',
                hintStyle: TextStyle(color: textSoft),
                prefixIcon: Icon(Icons.location_on_rounded, color: roseMain),
                filled: true,
                fillColor: surfaceColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: pinkPastel, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: pinkPastel, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: roseMain, width: 2),
                ),
              ),
            ),
          ],
          if (showLocationError)
            Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                orderType == 'Dine In'
                    ? 'MOHON ISI NOMOR MEJA YANG VALID (1–999)'
                    : 'MOHON ISI ALAMAT PENGANTARAN',
                style: TextStyle(color: roseMain, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  Widget paymentCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Method',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          SizedBox(height: 14),
          paymentTile(
            'QRIS',
            'QRIS',
            'Scan and pay with any e-wallet',
            Icons.qr_code_2_rounded,
          ),
          paymentTile(
            'Pay at Cashier',
            orderType == 'Delivery'
                ? 'Cash on Delivery (COD)'
                : 'Pay at Cashier',
            orderType == 'Delivery'
                ? 'Pay cash when your dessert arrives'
                : 'Pay in cash or card at the counter',
            Icons.point_of_sale_rounded,
          ),
        ],
      ),
    );
  }

  Widget voucherCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Voucher Saya',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          SizedBox(height: 8),
          if (app.uid.isEmpty)
            Text(
              'Login dari Akun untuk menggunakan voucher poin.',
              style: TextStyle(color: textSoft),
            ),
          if (app.uid.isNotEmpty &&
              app.vouchers.where((v) => v['usedBy'] == null).isEmpty)
            Text(
              'Belum ada voucher yang tersedia.',
              style: TextStyle(color: textSoft),
            ),
          for (final voucher in app.vouchers.where((v) => v['usedBy'] == null))
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: app.selectedVoucher == voucher['id'],
              title: Text('Diskon Rp20.000', style: TextStyle(color: textDark)),
              subtitle: Text(
                'Satu kali pakai, tidak digabung promo lain',
                style: TextStyle(color: textSoft),
              ),
              onChanged: (value) {
                saveQuietly(
                  app.chooseVoucher(
                    value == true ? voucher['id'] as String : '',
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget summaryCard() {
    final int subtotal = subtotalPrice();
    final int fee = deliveryFee();
    final int discount = promoDiscount();
    int grandTotal = subtotal + fee - discount;
    if (grandTotal < 0) {
      grandTotal = 0;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          SizedBox(height: 14),
          for (final line in app.cart)
            orderLine(
              name: line['name'] as String,
              variant: line['topping'] == true
                  ? '+ Extra Sweet Cream'
                  : 'Original',
              quantity: line['quantity'] as int,
              price: line['price'] as int,
              note: line['note'] as String,
            ),
          Divider(height: 24),
          priceRow('Subtotal', formatRupiah(subtotal)),
          priceRow(
            orderType == 'Delivery'
                ? 'Delivery Fee (5%)'
                : 'Dine In Service Fee',
            orderType == 'Delivery' ? formatRupiah(fee) : 'Free',
          ),
          if (discount > 0)
            priceRow(
              app.voucherAvailable
                  ? 'Voucher Poin'
                  : 'Promo ($activePromoCode)',
              '- ${formatRupiah(discount)}',
              valueColor: successGreen,
            ),
          Divider(height: 24),
          priceRow('Total', formatRupiah(grandTotal), big: true),
          SizedBox(height: 18),
          pinkButton(
            text: 'Place Order',
            icon: Icons.check_circle_outline_rounded,
            onPressed: () {
              final bool invalid = orderType == 'Dine In'
                  ? !RegExp(r'^[1-9][0-9]{0,2}$').hasMatch(tableInput.trim())
                  : deliveryAddress.trim().isEmpty;

              if (invalid) {
                setState(() {
                  showLocationError = true;
                });
                showTopNotification(
                  context,
                  orderType == 'Dine In'
                      ? 'MOHON ISI NOMOR MEJA YANG VALID (1–999)'
                      : 'Please input your delivery address',
                  icon: Icons.warning_amber_rounded,
                  iconColor: roseMain,
                );
              } else if (paymentMethod.isEmpty) {
                showTopNotification(
                  context,
                  'MOHON PILIH METODE PEMBAYARAN',
                  icon: Icons.warning_amber_rounded,
                  iconColor: roseMain,
                );
              } else {
                if (app.cart.isEmpty) {
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PembayaranPage()),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: subAppBar(context),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 1000),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isSmallWidth = constraints.maxWidth < 800;
                  final header = sectionTitle(
                    'Checkout',
                    'Confirm your table or delivery details.',
                  );

                  if (isSmallWidth) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        header,
                        SizedBox(height: 16),
                        diningOptionCard(),
                        SizedBox(height: 16),
                        paymentCard(),
                        SizedBox(height: 16),
                        voucherCard(),
                        SizedBox(height: 16),
                        summaryCard(),
                      ],
                    );
                  } else {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        header,
                        SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  diningOptionCard(),
                                  SizedBox(height: 16),
                                  paymentCard(),
                                  SizedBox(height: 16),
                                  voucherCard(),
                                ],
                              ),
                            ),
                            SizedBox(width: 24),
                            Expanded(child: summaryCard()),
                          ],
                        ),
                      ],
                    );
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
