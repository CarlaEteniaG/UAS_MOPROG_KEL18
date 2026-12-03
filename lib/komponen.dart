// Layout mengacu pada project Cherinette kelompok.
// Sumber: https://github.com/marcellajessica/UAS_MobileProgramming_Kelompok18
import 'package:flutter/material.dart';

import 'data.dart';
import 'foto_menu.dart';
import 'home_page.dart';
import 'menu_page.dart';
import 'keranjang_page.dart';
import 'profile_page.dart';
import 'help_page.dart';

void goToTab(BuildContext context, int index, {String category = 'All'}) {
  Widget page = HomePage();
  if (index == 1) {
    page = MenuPage(initialCategory: category);
  }
  if (index == 2) {
    page = KeranjangPage();
  }
  if (index == 3) {
    page = ProfilePage();
  }

  Navigator.pushAndRemoveUntil(
    context,
    PageRouteBuilder(
      transitionDuration: Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    ),
        (route) => false,
  );
}

void showNotificationCenter(BuildContext context, VoidCallback onClosed) {
  final events = app.notifications.where((n) => n['uid'] == app.uid).toList();
  saveQuietly(app.readNotifications());
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: surfaceColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(22, 18, 22, 12),
          children: [
            Row(
              children: [
                Icon(Icons.notifications_active_rounded, color: roseMain),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Order & Delivery Notifications',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: textSoft),
                ),
              ],
            ),
            SizedBox(height: 12),
            if (events.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('Belum ada notifikasi.', style: TextStyle(color: textSoft)),
                ),
              ),
            for (final event in events) notificationCard(event),
          ],
        ),
      ),
    ),
  ).then((_) => onClosed());
}

// Status mengikuti isi notifikasi pada database, bukan status buatan.
Widget notificationCard(Map<String, dynamic> event) {
  final String body = '${event['body'] ?? ''}';
  final String title = '${event['title'] ?? ''}';
  final String message = body.toLowerCase();
  String tag = 'INFO';
  IconData icon = Icons.notifications_outlined;
  Color accent = roseDark;
  if (message.contains('menunggu') && message.contains('pembayaran')) {
    tag = 'UNPAID';
    icon = Icons.schedule_rounded;
    accent = Colors.redAccent;
  } else if (message.startsWith('pembayaran diterima') || message == 'diproses') {
    tag = 'PAID';
    icon = Icons.check_circle_rounded;
    accent = successGreen;
  } else if (message == 'selesai') {
    tag = 'DONE';
    icon = Icons.check_circle_rounded;
    accent = successGreen;
  } else if (message == 'dibatalkan') {
    tag = 'CANCELLED';
    icon = Icons.cancel_outlined;
    accent = Colors.redAccent;
  }
  final Color badgeBg = accent.withOpacity(app.darkMode ? 0.20 : 0.12);
  final created = DateTime.tryParse('${event['created'] ?? ''}')?.toLocal();
  final String time = created == null
      ? '${event['created'] ?? ''}'
      : '${created.day.toString().padLeft(2, '0')}/${created.month.toString().padLeft(2, '0')}/${created.year} '
      '${created.hour.toString().padLeft(2, '0')}:${created.minute.toString().padLeft(2, '0')}';

  return Container(
    margin: EdgeInsets.only(bottom: 12),
    padding: EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: app.darkMode ? surfaceColor : Color(0xFFFFFAFC),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: pinkPastel),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(color: badgeBg, shape: BoxShape.circle),
          child: Icon(icon, color: accent, size: 22),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textDark)),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(10)),
                    child: Text(tag, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: accent)),
                  ),
                ],
              ),
              SizedBox(height: 4),
              Text(body, style: TextStyle(fontSize: 13, color: textSoft)),
              SizedBox(height: 4),
              Text(time, style: TextStyle(fontSize: 11, color: textSoft)),
            ],
          ),
        ),
      ],
    ),
  );
}

class MainScaffold extends StatefulWidget {
  final int currentIndex;
  final Widget body;
  final Widget? floatingActionButton;

  const MainScaffold({
    super.key,
    required this.currentIndex,
    required this.body,
    this.floatingActionButton,
  });

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  Widget cartIcon(bool selected) {
    return Badge(
      isLabelVisible: totalItems() > 0,
      label: Text('${totalItems()}'),
      backgroundColor: roseMain,
      child: Icon(
        selected ? Icons.shopping_bag_rounded : Icons.shopping_bag_outlined,
      ),
    );
  }

  void selectTab(BuildContext context, int index) {
    if (index != widget.currentIndex) {
      goToTab(context, index);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 800;

        return Scaffold(
          backgroundColor: surfaceColor,
          appBar: AppBar(
            backgroundColor: pinkPastel,
            surfaceTintColor: pinkPastel,
            elevation: 0,
            centerTitle: true,
            toolbarHeight: 66,
            leading: widget.currentIndex != 0
                ? IconButton(
              tooltip: 'Back to Home',
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: roseDark,
              ),
              onPressed: () {
                goToTab(context, 0);
              },
            )
                : null,
            title: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(appName, style: brandStyle(40, roseDark)),
            ),
            actions: [
              IconButton(
                tooltip: 'Notifications',
                onPressed: () {
                  showNotificationCenter(context, () {
                    if (mounted) {
                      setState(() {});
                    }
                  });
                },
                icon: Badge(
                  isLabelVisible: unreadNotifCount > 0,
                  label: Text('$unreadNotifCount'),
                  backgroundColor: roseDark,
                  child: Icon(Icons.notifications_outlined, color: roseDark),
                ),
              ),
              HelpAction(),
            ],
          ),
          body: isWide
              ? Row(
            children: [
              NavigationRail(
                selectedIndex: widget.currentIndex,
                backgroundColor: surfaceColor,
                indicatorColor: pinkPastel,
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: (index) {
                  selectTab(context, index);
                },
                destinations: [
                  NavigationRailDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: Text('Home'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.cake_outlined),
                    selectedIcon: Icon(Icons.cake_rounded),
                    label: Text('Menu'),
                  ),
                  NavigationRailDestination(
                    icon: cartIcon(false),
                    selectedIcon: cartIcon(true),
                    label: Text('Cart'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: Text('Profile'),
                  ),
                ],
              ),
              VerticalDivider(width: 1),
              Expanded(child: widget.body),
            ],
          )
              : widget.body,
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
            selectedIndex: widget.currentIndex,
            backgroundColor: surfaceColor,
            surfaceTintColor: surfaceColor,
            indicatorColor: pinkPastel,
            onDestinationSelected: (index) {
              selectTab(context, index);
            },
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.cake_outlined),
                selectedIcon: Icon(Icons.cake_rounded),
                label: 'Menu',
              ),
              NavigationDestination(
                icon: cartIcon(false),
                selectedIcon: cartIcon(true),
                label: 'Cart',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Akun',
              ),
            ],
          ),
          floatingActionButton: widget.floatingActionButton,
        );
      },
    );
  }
}

AppBar subAppBar(BuildContext context, {bool showHelp = true}) {
  return AppBar(
    backgroundColor: pinkPastel,
    surfaceTintColor: pinkPastel,
    elevation: 0,
    centerTitle: true,
    toolbarHeight: 66,
    leading: IconButton(
      icon: Icon(Icons.arrow_back_ios_new_rounded, color: roseDark),
      onPressed: () {
        Navigator.pop(context);
      },
    ),
    title: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(appName, style: brandStyle(40, roseDark)),
    ),
    actions: [if (showHelp) HelpAction()],
  );
}

BoxDecoration cardBox() {
  return BoxDecoration(
    color: surfaceColor,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: Color(0xFFFCE4EC), width: 1.2),
    boxShadow: [
      BoxShadow(color: shadowPink, blurRadius: 14, offset: Offset(0, 5)),
    ],
  );
}

Widget sectionTitle(String title, String subtitle) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textDark,
        ),
      ),
      SizedBox(height: 4),
      Text(subtitle, style: TextStyle(fontSize: 14, color: textSoft)),
    ],
  );
}

Widget pinkButton({
  required String text,
  required VoidCallback onPressed,
  IconData? icon,
  bool outlined = false,
}) {
  final Widget label = Text(
    text,
    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  );
  final RoundedRectangleBorder shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );

  Widget button;
  if (outlined) {
    final ButtonStyle style = OutlinedButton.styleFrom(
      foregroundColor: roseMain,
      side: BorderSide(color: roseMain, width: 2),
      shape: shape,
    );
    button = icon == null
        ? OutlinedButton(onPressed: onPressed, style: style, child: label)
        : OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: label,
      style: style,
    );
  } else {
    final ButtonStyle style = ElevatedButton.styleFrom(
      backgroundColor: roseMain,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: shape,
    );
    button = icon == null
        ? ElevatedButton(onPressed: onPressed, style: style, child: label)
        : ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: label,
      style: style,
    );
  }

  return SizedBox(
    width: double.infinity,
    height: 52 * app.fontScale,
    child: button,
  );
}

Widget priceRow(
    String label,
    String value, {
      bool big = false,
      Color? valueColor,
    }) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: big ? 17 : 14,
              fontWeight: big ? FontWeight.bold : FontWeight.normal,
              color: big ? textDark : textSoft,
            ),
          ),
        ),
        SizedBox(width: 10),
        Text(
          value,
          style: TextStyle(
            fontSize: big ? 19 : 14,
            fontWeight: FontWeight.bold,
            color: valueColor ?? (big ? roseMain : textDark),
          ),
        ),
      ],
    ),
  );
}

Widget qtyStepper({
  required int value,
  required VoidCallback onMinus,
  required VoidCallback onPlus,
}) {
  return Material(
    color: pinkSoft,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onMinus,
          child: Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.remove_rounded, size: 18, color: roseDark),
          ),
        ),
        SizedBox(
          width: 28,
          child: Center(
            child: Text(
              '$value',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
          ),
        ),
        InkWell(
          onTap: onPlus,
          child: Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.add_rounded, size: 18, color: roseDark),
          ),
        ),
      ],
    ),
  );
}

Widget emptyState({
  required IconData icon,
  required String title,
  required String message,
  String? buttonText,
  VoidCallback? onPressed,
}) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 36),
    decoration: cardBox(),
    child: Column(
      children: [
        Container(
          padding: EdgeInsets.all(22),
          decoration: BoxDecoration(color: pinkSoft, shape: BoxShape.circle),
          child: Icon(icon, size: 48, color: roseMain),
        ),
        SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: textSoft),
        ),
        if (buttonText != null && onPressed != null) ...[
          SizedBox(height: 20),
          SizedBox(
            width: 220,
            child: pinkButton(text: buttonText, onPressed: onPressed),
          ),
        ],
      ],
    ),
  );
}

Widget menuCard({
  required int id,
  required VoidCallback onOpen,
  required VoidCallback onAdd,
  required VoidCallback onFavorite,
}) {
  final bool liked = isFavorite(id);

  return GestureDetector(
    onTap: onOpen,
    child: Container(
      decoration: cardBox(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: fotoMakanan(foodImageOf(id))),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: surfaceColor.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        foodCountryOf(id),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: roseDark,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onFavorite,
                      child: Container(
                        padding: EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: roseMain,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    foodCategoryOf(id),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: textSoft,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    foodNameOf(id),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    foodDescriptionOf(id),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: textSoft),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatRupiah(foodPriceOf(id)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: roseMain,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onAdd,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: roseMain,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (qtyOf(id) > 0)
                    TextButton(
                      onPressed: onAdd,
                      child: Text(
                        'Ditambahkan: ${qtyOf(id)} • Edit',
                        style: TextStyle(color: roseMain, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget cartLine({
  required String name,
  required String variant,
  required String imageUrl,
  required int price,
  required int quantity,
  required String note,
  required VoidCallback onMinus,
  required VoidCallback onPlus,
  required VoidCallback onRemove,
}) {
  return Container(
    margin: EdgeInsets.only(bottom: 14),
    padding: EdgeInsets.all(12),
    decoration: cardBox(),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(width: 82, height: 82, child: fotoMakanan(imageUrl)),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onRemove,
                    child: Icon(Icons.close_rounded, size: 20, color: textSoft),
                  ),
                ],
              ),
              if (variant != '')
                Text(variant, style: TextStyle(fontSize: 12, color: textSoft)),
              if (note != 'No notes')
                Text(
                  'Note: $note',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: roseMain,
                  ),
                ),
              SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatRupiah(price * quantity),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: roseMain,
                      ),
                    ),
                  ),
                  qtyStepper(value: quantity, onMinus: onMinus, onPlus: onPlus),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget orderLine({
  required String name,
  required String variant,
  required int quantity,
  required int price,
  required String note,
}) {
  return Padding(
    padding: EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: textDark,
                ),
              ),
              if (variant != '')
                Text(variant, style: TextStyle(fontSize: 12, color: textSoft)),
              Text(
                '$quantity x ${formatRupiah(price)}',
                style: TextStyle(fontSize: 12, color: textSoft),
              ),
              if (note != 'No notes')
                Text(
                  'Note: $note',
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: roseMain,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(width: 10),
        Text(
          formatRupiah(price * quantity),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
      ],
    ),
  );
}
