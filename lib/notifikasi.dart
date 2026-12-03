import 'package:flutter/material.dart';

import 'data.dart';
import 'komponen.dart';

void showTopNotification(
  BuildContext context,
  String message, {
  IconData icon = Icons.check_circle_rounded,
  Color iconColor = successGreen,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry entry;

  entry = OverlayEntry(
    builder: (context) {
      return TopNotification(
        message: message,
        icon: icon,
        iconColor: iconColor,
        onFinished: () {
          entry.remove();
        },
      );
    },
  );

  overlay.insert(entry);
}

class TopNotification extends StatefulWidget {
  final String message;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onFinished;

  const TopNotification({
    super.key,
    required this.message,
    required this.icon,
    required this.iconColor,
    required this.onFinished,
  });

  @override
  State<TopNotification> createState() => _TopNotificationState();
}

class _TopNotificationState extends State<TopNotification> {
  bool visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 50), () {
      if (mounted) {
        setState(() => visible = true);
      }
    });
    Future.delayed(Duration(milliseconds: 2600), () {
      if (mounted) {
        setState(() => visible = false);
      }
    });
    Future.delayed(Duration(milliseconds: 3100), () {
      widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 460),
              child: AnimatedSlide(
                offset: visible ? Offset.zero : Offset(0, -2),
                duration: Duration(milliseconds: 400),
                curve: Curves.easeOutBack,
                child: AnimatedOpacity(
                  opacity: visible ? 1 : 0,
                  duration: Duration(milliseconds: 300),
                  child: Material(
                    color: surfaceColor,
                    elevation: 10,
                    shadowColor: shadowPink,
                    borderRadius: BorderRadius.circular(18),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(widget.icon, color: widget.iconColor, size: 26),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.message,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget dialogRow(
  String label,
  String value, {
  bool bold = false,
  Color? valueColor,
}) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 13, color: textSoft)),
        ),
        SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              color: valueColor ?? (bold ? roseMain : textDark),
            ),
          ),
        ),
      ],
    ),
  );
}

void showOrderSuccessDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final bool isPaid = lastOrderPayStatus == 'PAID';

      return Dialog(
        backgroundColor: surfaceColor,
        insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(scale: value, child: child);
                  },
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: successGreen,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x553DBE7A),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 52,
                    ),
                  ),
                ),
                SizedBox(height: 18),
                Text(
                  'Order Placed Successfully!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  lastOrderDeliveryStatus,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: textSoft),
                ),
                SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: pinkPastel),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      dialogRow('Order No.', lastOrderNumber),
                      dialogRow('Order Type', lastOrderType),
                      dialogRow(
                        lastOrderType == 'Dine In' ? 'Table' : 'Destination',
                        lastOrderLocation,
                      ),
                      dialogRow('Payment', lastOrderPayment),
                      dialogRow(
                        'Payment Status',
                        lastOrderPayStatus,
                        valueColor: isPaid ? successGreen : Colors.redAccent,
                      ),
                      Divider(height: 22),
                      Text(
                        'Items',
                        style: TextStyle(fontSize: 13, color: textSoft),
                      ),
                      SizedBox(height: 4),
                      Text(
                        lastOrderItems,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                          color: textDark,
                        ),
                      ),
                      Divider(height: 22),
                      dialogRow('Subtotal', formatRupiah(lastOrderSubtotal)),
                      if (lastOrderFee > 0)
                        dialogRow(
                          'Delivery Fee (5%)',
                          formatRupiah(lastOrderFee),
                        ),
                      if (lastOrderDiscount > 0)
                        dialogRow(
                          'Promo Discount',
                          '- ${formatRupiah(lastOrderDiscount)}',
                          valueColor: successGreen,
                        ),
                      dialogRow(
                        'Total',
                        formatRupiah(lastOrderTotal),
                        bold: true,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: pinkSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.stars_rounded, color: roseMain, size: 20),
                      SizedBox(width: 8),
                      Text(
                        lastOrderPoints > 0
                            ? 'You earned +$lastOrderPoints Cherry Points'
                            : 'Poin masuk setelah konfirmasi kasir',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: roseDark,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                pinkButton(
                  text: 'Back to Home',
                  icon: Icons.home_rounded,
                  onPressed: () => goToTab(context, 0),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
