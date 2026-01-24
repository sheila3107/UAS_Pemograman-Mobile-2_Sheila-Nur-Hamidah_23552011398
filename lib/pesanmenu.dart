import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'detail_menu.dart';
import 'cart.dart';

class PesanMenuPage extends StatefulWidget {
  const PesanMenuPage({super.key});

  @override
  State<PesanMenuPage> createState() => _PesanMenuPageState();
}

class _PesanMenuPageState extends State<PesanMenuPage> {
  final supabase = Supabase.instance.client;
  String selectedCategory = 'Semua';
  List<Map<String, dynamic>> cartItems = [];

  final Color primaryColor = const Color(0xFFB34D3D);
  final Color bgColor = const Color(0xFFFDF8F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Selamat Datang di", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
            Text("FoodZone Palace", style: TextStyle(color: primaryColor, fontWeight: FontWeight.w900, fontSize: 24)),
          ],
        ),
        actions: [
          _buildCartBadge(),
          const SizedBox(width: 15),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(child: _buildMenuGrid()),
        ],
      ),
    );
  }

  Widget _buildCartBadge() {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CartPage(cart: cartItems))),
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.shopping_basket_rounded, color: Colors.white),
            ),
            if (cartItems.isNotEmpty)
              CircleAvatar(
                radius: 10,
                backgroundColor: Colors.amber,
                child: Text(cartItems.length.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    List<String> categories = ['Semua', 'Makanan', 'Minuman', 'Dessert', 'Camilan'];
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          bool isSelected = selectedCategory == categories[index];
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
            child: ChoiceChip(
              label: Text(categories[index]),
              selected: isSelected,
              selectedColor: primaryColor,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(color: isSelected ? Colors.white : primaryColor, fontWeight: FontWeight.bold),
              onSelected: (val) => setState(() => selectedCategory = categories[index]),
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuGrid() {
    return FutureBuilder(
      future: selectedCategory == 'Semua' 
          ? supabase.from('menu').select() 
          : supabase.from('menu').select().eq('category', selectedCategory),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryColor));
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("Menu Kosong"));
        
        final data = snapshot.data as List;
        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 20, mainAxisSpacing: 20
          ),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];
            return TweenAnimationBuilder(
              duration: Duration(milliseconds: 400 + (index * 100)),
              tween: Tween<double>(begin: 0, end: 1),
              builder: (context, double value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(offset: Offset(0, 50 * (1 - value)), child: child),
                );
              },
              child: GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => DetailMenuPage(
                  item: item, 
                  onAddToCart: (p) => setState(() => cartItems.add(p))
                ))),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Hero(
                          tag: item['id'],
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(25),
                              image: DecorationImage(image: NetworkImage(item['image_url']), fit: BoxFit.cover),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text("Rp ${item['price']}", style: TextStyle(color: primaryColor, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}