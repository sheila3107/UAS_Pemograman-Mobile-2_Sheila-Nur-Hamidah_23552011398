import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; 
import 'login.dart';
import 'reservation.dart';
import 'history.dart';
import 'pesanmenu.dart'; 

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String _selectedCategory = "Makanan Berat";
  final List<String> _categories = ["Makanan Berat", "Minuman", "Dessert", "Cemilan"];

  final User? user = Supabase.instance.client.auth.currentUser;

  final List<Map<String, String>> _allProducts = [
    {"title": "Meat Meat Pizza", "price": "60000", "img": "assets/images/pizza.png", "cat": "Makanan Berat", "desc": "Pizza premium dengan topping daging melimpah dan keju mozarella lumer."},
    {"title": "Chicken Soup", "price": "35000", "img": "assets/images/chicken.png", "cat": "Makanan Berat", "desc": "Sup ayam hangat dengan sayuran segar dan kaldu pilihan."},
    {"title": "Mac N Cheese", "price": "40000", "img": "assets/images/mac.png", "cat": "Makanan Berat", "desc": "Makaroni lembut dengan saus keju yang creamy."},
    {"title": "Strawberry Smoothie", "price": "25000", "img": "assets/images/strawberry.png", "cat": "Minuman", "desc": "Minuman segar dari buah strawberry asli."},
    {"title": "Coffee Latte", "price": "20000", "img": "assets/images/coffe.png", "cat": "Minuman", "desc": "Perpaduan espresso dan susu lembut."},
    {"title": "Classic Tiramisu", "price": "45000", "img": "assets/images/tiramisu.png", "cat": "Dessert", "desc": "Kue khas Italia dengan aroma kopi yang kuat."},
    {"title": "Bagels Cream", "price": "30000", "img": "assets/images/bagels.png", "cat": "Cemilan", "desc": "Bagel panggang dengan isian cream cheese."},
  ];

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> filteredProducts = _allProducts
        .where((p) => p['cat'] == _selectedCategory)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F2),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 130,
              pinned: true,
              backgroundColor: const Color(0xFFB34D3D),
              elevation: 0,
              automaticallyImplyLeading: false,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
              flexibleSpace: FlexibleSpaceBar(background: _buildCompactHeaderContent()),
            ),
          ];
        },
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(25),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user != null 
                              ? "Hello,\n${user!.email!.split('@')[0]}!" 
                              : "Delicious\nFood Is\nWaiting For You",
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF212121), height: 1.1),
                          ),
                          const SizedBox(height: 20),
                          const Text("Categories", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 15),
                    _buildFloatingPizzaCard(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Row(
                  children: [
                    Text("$_selectedCategory ", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const Text("🔥", style: TextStyle(fontSize: 20)),
                  ],
                ),
              ),
              _buildTopGrid(filteredProducts),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavbar(),
    );
  }

  Widget _buildCompactHeaderContent() {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 45, 25, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset('assets/images/logo.png', height: 35),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("FOODZONE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      Text("Delicious Delivery", style: TextStyle(color: Colors.white70, fontSize: 8)),
                    ],
                  ),
                ],
              ),
              _buildAuthButton(),
            ],
          ),
          const SizedBox(height: 15),
          _buildCategoryTabs(),
        ],
      ),
    );
  }

  Widget _buildAuthButton() {
    bool isLoggedIn = user != null;
    return GestureDetector(
      onTap: () async {
        if (isLoggedIn) {
          await Supabase.instance.client.auth.signOut();
          if (mounted) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const LoginPage()));
          }
        } else {
          Navigator.push(context, MaterialPageRoute(builder: (c) => const LoginPage()));
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
        child: Row(
          children: [
            Text(isLoggedIn ? "Logout" : "Login", 
                style: const TextStyle(color: Color(0xFFB34D3D), fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(width: 4),
            Icon(isLoggedIn ? Icons.logout : Icons.person, color: const Color(0xFFB34D3D), size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((cat) {
          bool isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 18),
            child: GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: Column(
                children: [
                  Text(cat, style: TextStyle(color: isSelected ? Colors.white : Colors.white60, fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                  if (isSelected) Container(margin: const EdgeInsets.only(top: 2), height: 2, width: 15, color: Colors.white)
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTopGrid(List<Map<String, String>> products) {
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(50),
        child: Center(child: Text("Menu belum tersedia")),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
          childAspectRatio: 0.8,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final item = products[index];
          return GestureDetector(
            onTap: () {
              // PERBAIKAN: Hapus parameter 'item:' karena PesanMenuPage sekarang mandiri
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (c) => const PesanMenuPage())
              );
            },
            child: _buildMiniCard(item['title']!, item['price']!, item['img']!),
          );
        },
      ),
    );
  }

  Widget _buildMiniCard(String title, String price, String assetPath) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(15), 
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)]),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(assetPath, fit: BoxFit.cover, width: double.infinity))),
          const SizedBox(height: 5),
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
          Text(price, style: const TextStyle(fontSize: 11, color: Color(0xFFB34D3D), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildFloatingPizzaCard() {
    return GestureDetector(
      onTap: () {
        // PERBAIKAN: Hapus parameter 'item:'
        Navigator.push(
          context, 
          MaterialPageRoute(builder: (c) => const PesanMenuPage())
        );
      },
      child: Container(
        width: 130, height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          image: const DecorationImage(image: AssetImage('assets/images/pizza.png'), fit: BoxFit.cover),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
          border: Border.all(color: const Color(0xFFB34D3D), width: 2),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.7)]),
          ),
          padding: const EdgeInsets.all(10),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("PROMO", style: TextStyle(color: Colors.orange, fontSize: 8, fontWeight: FontWeight.bold)),
              Text("Meat Pizza", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
              Text("60k", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavbar() {
    return Container(
      height: 70, margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: const Color(0xFFB34D3D), borderRadius: BorderRadius.circular(25)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(icon: const Icon(Icons.home, color: Colors.white), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.shopping_basket, color: Colors.white54),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (c) => const ReservationPage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.restaurant_menu, color: Colors.white54),
            onPressed: () {
              // PERBAIKAN: Hapus parameter 'item:'
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (c) => const PesanMenuPage())
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white54),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (c) => const HistoryPage()));
            },
          ),
        ],
      ),
    );
  }
}