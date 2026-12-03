import 'package:flutter/material.dart';

import 'data.dart';
import 'komponen.dart';
import 'checkout_page.dart';
import 'detail_menu_page.dart';

class KeranjangPage extends StatefulWidget {
  const KeranjangPage({super.key});
  @override
  State<KeranjangPage> createState() => _KeranjangPageState();
}

class _KeranjangPageState extends State<KeranjangPage> {
  Widget cartItems() {
    return Column(
      children: [
        for (final line in app.cart) ...[
          cartLine(
            name: line['name'] as String,
            variant: line['topping'] == true
                ? '+ Extra Sweet Cream'
                : 'Original',
            imageUrl: line['image'] as String,
            price: line['price'] as int,
            quantity: line['quantity'] as int,
            note: line['note'] as String,
            onMinus: () {
              saveQuietly(
                app.quantity(
                  line['lineId'] as String,
                  (line['quantity'] as int) - 1,
                ),
              );
            },
            onPlus: () {
              saveQuietly(
                app.quantity(
                  line['lineId'] as String,
                  (line['quantity'] as int) + 1,
                ),
              );
            },
            onRemove: () {
              saveQuietly(app.quantity(line['lineId'] as String, 0));
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailMenuPage(
                      foodId: line['foodId'] as int,
                      editId: line['lineId'] as String,
                    ),
                  ),
                );
              },
              child: Text('Edit pesanan', style: TextStyle(color: roseMain)),
            ),
          ),
        ],
      ],
    );
  }

  Widget summaryCard() {
    return Container(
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
          priceRow('Items (${totalItems()})', formatRupiah(subtotalPrice())),
          if (app.discount > 0)
            priceRow(
              'Discount',
              '- ${formatRupiah(app.discount)}',
              valueColor: successGreen,
            ),
          Divider(height: 24),
          priceRow('Estimated Total', formatRupiah(app.total), big: true),
          SizedBox(height: 8),
          Text(
            'Ongkir berlaku untuk Delivery.',
            style: TextStyle(fontSize: 12, color: textSoft),
          ),
          SizedBox(height: 18),
          pinkButton(
            text: 'Checkout',
            icon: Icons.arrow_forward,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CheckoutPage()),
              );
            },
          ),
          SizedBox(height: 10),
          pinkButton(
            text: 'Clear Cart',
            outlined: true,
            icon: Icons.delete_outline,
            onPressed: () {
              saveQuietly(clearCart());
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    return MainScaffold(
      currentIndex: 2,
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 1000),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionTitle(
                    'My Cart',
                    'Review your sweet picks before checkout.',
                  ),
                  SizedBox(height: 16),
                  if (app.cart.isEmpty)
                    emptyState(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Your cart is empty',
                      message: 'Pilih makanan dari Menu.',
                      buttonText: 'Browse Desserts',
                      onPressed: () => goToTab(context, 1),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 760) {
                          return Column(children: [cartItems(), summaryCard()]);
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: cartItems()),
                            SizedBox(width: 24),
                            SizedBox(width: 340, child: summaryCard()),
                          ],
                        );
                      },
                    ),
                  if (saveError.isNotEmpty)
                    Text(
                      'Data belum tersimpan: $saveError',
                      style: TextStyle(color: Colors.red),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
