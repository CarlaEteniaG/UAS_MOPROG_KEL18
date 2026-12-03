// Layout mengacu pada project Cherinette kelompok.
// Sumber: https://github.com/marcellajessica/UAS_MobileProgramming_Kelompok18
import 'package:flutter/material.dart';

import 'data.dart';
import 'komponen.dart';
import 'notifikasi.dart';
import 'detail_menu_page.dart';
import 'menu_orders.dart';

class MenuPage extends StatefulWidget {
  final String initialCategory;

  const MenuPage({super.key, this.initialCategory = 'All'});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  late String category;
  String selectedCountry = 'All';
  String searchText = '';

  @override
  void initState() {
    super.initState();
    category = widget.initialCategory;
  }

  bool shows(int id) {
    final bool categoryOk = category == 'All' || category == foodCategoryOf(id);
    final bool countryOk =
        selectedCountry == 'All' || selectedCountry == foodCountryOf(id);
    final bool searchOk =
        foodNameOf(id).toLowerCase().contains(searchText.toLowerCase()) ||
        foodCountryOf(id).toLowerCase().contains(searchText.toLowerCase()) ||
        foodCategoryOf(id).toLowerCase().contains(searchText.toLowerCase());
    return categoryOk && countryOk && searchOk;
  }

  void openDetail(int id) {
    selectedFood = id;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailMenuPage()),
    ).then((value) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void addFood(int id) async {
    await showFoodOrders(context, id);
    if (mounted) {
      setState(() {});
    }
  }

  void likeFood(int id) async {
    try {
      await toggleFavorite(id);
      if (!mounted) {
        return;
      }
      setState(() {});
      showTopNotification(
        context,
        isFavorite(id)
            ? 'Added to your favorites'
            : 'Removed from your favorites',
        icon: isFavorite(id)
            ? Icons.favorite_rounded
            : Icons.heart_broken_rounded,
        iconColor: roseMain,
      );
    } catch (error) {
      if (mounted) {
        showTopNotification(context, 'Favorit belum tersimpan: $error');
      }
    }
  }

  Widget card(int id) {
    return menuCard(
      id: id,
      onOpen: () => openDetail(id),
      onAdd: () => addFood(id),
      onFavorite: () => likeFood(id),
    );
  }

  Widget categoryChip(String label, IconData icon) {
    final bool selected = category == label;

    return Padding(
      padding: EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () {
          setState(() {
            category = label;
          });
        },
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? roseMain : surfaceColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? roseMain : pinkPastel,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: selected ? Colors.white : roseMain),
              SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : roseDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget countryChip(String countryLabel) {
    final bool selected = selectedCountry == countryLabel;

    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedCountry = countryLabel;
          });
        },
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? roseDark : pinkSoft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            countryLabel == 'All' ? 'All Country' : countryLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: selected ? Colors.white : roseDark,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    int visibleCount = 0;
    for (int i = 1; i <= 20; i++) {
      if (shows(i)) {
        visibleCount++;
      }
    }

    return MainScaffold(
      currentIndex: 1,
      floatingActionButton: totalItems() > 0
          ? FloatingActionButton.extended(
              onPressed: () => goToTab(context, 2),
              backgroundColor: roseMain,
              foregroundColor: Colors.white,
              icon: Icon(Icons.shopping_bag_rounded),
              label: Text(
                'View Cart  •  ${totalItems()} items  •  ${formatRupiah(subtotalPrice())}',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 1000),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionTitle('Dessert Menu', 'What are you craving today?'),
                  SizedBox(height: 16),
                  // Search box
                  TextField(
                    onChanged: (value) {
                      setState(() {
                        searchText = value.trim();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search',
                      hintStyle: TextStyle(color: textSoft),
                      prefixIcon: Icon(Icons.search_rounded, color: roseMain),
                      filled: true,
                      fillColor: pinkSoft.withValues(alpha: 0.45),
                      contentPadding: EdgeInsets.symmetric(vertical: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(color: roseMain, width: 2),
                      ),
                    ),
                  ),
                  SizedBox(height: 14),
                  // Filter 4 Kategori
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        categoryChip('All', Icons.apps_rounded),
                        categoryChip('Pastry & Cake', Icons.cake_rounded),
                        categoryChip('Chilled & Ice', Icons.icecream_rounded),
                        categoryChip(
                          'Traditional & Mochi',
                          Icons.bakery_dining_rounded,
                        ),
                        categoryChip('Sweet Drinks', Icons.local_cafe_rounded),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  // Filter 10 Negara Asal Dessert
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: Icon(
                            Icons.public_rounded,
                            size: 18,
                            color: roseMain,
                          ),
                        ),
                        countryChip('All'),
                        countryChip('Jepang'),
                        countryChip('Korea Selatan'),
                        countryChip('Thailand'),
                        countryChip('Indonesia'),
                        countryChip('Italia'),
                        countryChip('Prancis'),
                        countryChip('Amerika Serikat'),
                        countryChip('Turki'),
                        countryChip('Taiwan'),
                        countryChip('Malaysia'),
                      ],
                    ),
                  ),
                  SizedBox(height: 18),
                  if (visibleCount == 0)
                    emptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No dessert found',
                      message: 'Try resetting the country or category filter.',
                    )
                  else
                    GridView(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 260,
                        mainAxisExtent: 375 * app.fontScale,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                      ),
                      children: [
                        for (int i = 1; i <= 20; i++)
                          if (shows(i)) card(i),
                      ],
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
