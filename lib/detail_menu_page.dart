import 'package:flutter/material.dart';

import 'data.dart';
import 'foto_menu.dart';
import 'komponen.dart';
import 'notifikasi.dart';

class DetailMenuPage extends StatefulWidget {
  final int? foodId;
  final String? editId;
  const DetailMenuPage({super.key, this.foodId, this.editId});

  @override
  State<DetailMenuPage> createState() => _DetailMenuPageState();
}

class _DetailMenuPageState extends State<DetailMenuPage> {
  int quantity = 1;
  bool extraSweetCream = false;
  late int _id;
  bool saving = false;
  final noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _id = widget.foodId ?? selectedFood;
    if (widget.editId != null) {
      for (final line in app.cart) {
        if (line['lineId'] == widget.editId) {
          quantity = line['quantity'] as int;
          extraSweetCream = line['topping'] as bool;
          noteController.text = line['note'] == 'No notes'
              ? ''
              : line['note'] as String;
        }
      }
    }
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    final String foodName = foodNameOf(_id);
    final String foodDescription = foodDescriptionOf(_id);
    final String foodImage = foodImageOf(_id);
    final String country = foodCountryOf(_id);
    final String category = foodCategoryOf(_id);

    int finalPrice = foodPriceOf(_id) + (extraSweetCream ? 5000 : 0);

    return Scaffold(
      backgroundColor: pinkBackground,
      appBar: subAppBar(context),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isSmallWidth = constraints.maxWidth < 800;

          final photo = ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: SizedBox(
              width: double.infinity,
              height: isSmallWidth ? 250 : 460,
              child: fotoMakanan(foodImage),
            ),
          );

          final info = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: pinkSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '$country • $category',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: roseDark,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      foodName,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      try {
                        await toggleFavorite(_id);
                      } catch (error) {
                        if (context.mounted) {
                          showTopNotification(
                            context,
                            'Favorit belum tersimpan: $error',
                          );
                        }
                        return;
                      }
                      if (!context.mounted) {
                        return;
                      }
                      setState(() {});
                      showTopNotification(
                        context,
                        isFavorite(_id)
                            ? 'Added to your favorites'
                            : 'Removed from your favorites',
                        icon: isFavorite(_id)
                            ? Icons.favorite_rounded
                            : Icons.heart_broken_rounded,
                        iconColor: roseMain,
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: shadowPink,
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        isFavorite(_id)
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: roseMain,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Text(
                formatRupiah(finalPrice),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: roseMain,
                ),
              ),
              SizedBox(height: 12),
              Text(
                foodDescription,
                style: TextStyle(fontSize: 15, height: 1.5, color: textSoft),
              ),
              SizedBox(height: 20),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: extraSweetCream ? pinkSoft : surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: extraSweetCream ? roseMain : pinkPastel,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.icecream_rounded, color: roseMain),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Extra Sweet Whipped Cream  + Rp 5.000',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                    ),
                    Switch(
                      value: extraSweetCream,
                      activeTrackColor: roseMain,
                      onChanged: (value) {
                        setState(() {
                          extraSweetCream = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Quantity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textDark,
                ),
              ),
              SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: qtyStepper(
                  value: quantity,
                  onMinus: () {
                    setState(() {
                      if (quantity > 1) {
                        quantity--;
                      }
                    });
                  },
                  onPlus: () {
                    setState(() {
                      quantity++;
                    });
                  },
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Sweetness / Order Notes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textDark,
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: noteController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'e.g. Less sweet, extra ice, no nuts (optional)',
                  hintStyle: TextStyle(color: textSoft),
                  filled: true,
                  fillColor: surfaceColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: pinkPastel, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: pinkPastel, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: roseMain, width: 2),
                  ),
                ),
              ),
            ],
          );

          if (isSmallWidth) {
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 700),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [photo, SizedBox(height: 22), info],
                    ),
                  ),
                ),
              ),
            );
          } else {
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 1100),
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: photo),
                        SizedBox(width: 32),
                        Expanded(flex: 6, child: info),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          boxShadow: [
            BoxShadow(color: shadowPink, blurRadius: 18, offset: Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(fontSize: 12, color: textSoft),
                        ),
                        Text(
                          formatRupiah(finalPrice * quantity),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: roseMain,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    pinkButton(
                      text: saving
                          ? 'Menyimpan...'
                          : (widget.editId == null
                                ? 'Add to Cart'
                                : 'Simpan Perubahan'),
                      icon: Icons.shopping_bag_rounded,
                      onPressed: () async {
                        if (saving) {
                          return;
                        }
                        setState(() {
                          saving = true;
                        });
                        try {
                          await addToCart(
                            _id,
                            extraSweetCream,
                            quantity,
                            noteController.text,
                            editId: widget.editId,
                          );
                          if (!context.mounted) {
                            return;
                          }
                          Navigator.pop(context);
                        } catch (error) {
                          if (!context.mounted) {
                            return;
                          }
                          setState(() {
                            saving = false;
                          });
                          showTopNotification(
                            context,
                            'Pesanan belum tersimpan: $error',
                          );
                        }
                      },
                    ),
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
