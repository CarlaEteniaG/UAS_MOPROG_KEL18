import 'package:flutter/material.dart';

import 'data.dart';
import 'detail_menu_page.dart';
import 'komponen.dart';

Future<void> showFoodOrders(BuildContext context, int id) async {
  if (cartFor(id).isEmpty) {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailMenuPage(foodId: id)),
    );
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: surfaceColor,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, redraw) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionTitle(foodNameOf(id), 'Pesananmu di keranjang'),
                  SizedBox(height: 14),
                  for (final line in cartFor(id))
                    Container(
                      padding: EdgeInsets.all(12),
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: cardBox(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line['topping'] == true
                                ? '+ Extra Sweet Cream'
                                : 'Original',
                            style: TextStyle(
                              color: textDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${line['note']}',
                            style: TextStyle(color: textSoft),
                          ),
                          Text(
                            formatRupiah(
                              (line['price'] as int) *
                                  (line['quantity'] as int),
                            ),
                            style: TextStyle(color: roseMain),
                          ),
                          SizedBox(height: 8),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              qtyStepper(
                                value: line['quantity'] as int,
                                onMinus: () async {
                                  await app.quantity(
                                    line['lineId'] as String,
                                    (line['quantity'] as int) - 1,
                                  );
                                  if (sheetContext.mounted) {
                                    redraw(() {});
                                  }
                                },
                                onPlus: () async {
                                  await app.quantity(
                                    line['lineId'] as String,
                                    (line['quantity'] as int) + 1,
                                  );
                                  if (sheetContext.mounted) {
                                    redraw(() {});
                                  }
                                },
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(sheetContext);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DetailMenuPage(
                                        foodId: id,
                                        editId: line['lineId'] as String,
                                      ),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Edit',
                                  style: TextStyle(color: roseMain),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  pinkButton(
                    text: 'Customize another',
                    outlined: true,
                    icon: Icons.add,
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailMenuPage(foodId: id),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
