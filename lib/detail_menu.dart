import 'package:flutter/material.dart';

class DetailMenuPage extends StatefulWidget {
  final Map<String, dynamic> item;
  final Function(Map<String, dynamic>) onAddToCart;

  const DetailMenuPage({super.key, required this.item, required this.onAddToCart});

  @override
  State<DetailMenuPage> createState() => _DetailMenuPageState();
}

class _DetailMenuPageState extends State<DetailMenuPage> {
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 350,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: widget.item['id'],
                child: Image.network(widget.item['image_url'], fit: BoxFit.cover),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(30),
              decoration: const BoxDecoration(
                color: Color(0xFFFDF8F5),
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(widget.item['title'], style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
                      Text("Rp ${widget.item['price']}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFFB34D3D))),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text("Deskripsi Rasa", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 10),
                  Text(widget.item['description'], style: TextStyle(color: Colors.grey[700], height: 1.6, fontSize: 16)),
                  const SizedBox(height: 30),
                  _buildQtySelector(),
                  const SizedBox(height: 100), // Spasi untuk button bawah
                ],
              ),
            ),
          )
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _buildAddButton(),
    );
  }

  Widget _buildQtySelector() {
    return Row(
      children: [
        const Text("Pesan Berapa?", style: TextStyle(fontWeight: FontWeight.bold)),
        const Spacer(),
        _counterBtn(Icons.remove, () => setState(() { if(qty > 1) qty--; })),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text("$qty", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        _counterBtn(Icons.add, () => setState(() => qty++)),
      ],
    );
  }

  Widget _counterBtn(IconData icon, VoidCallback action) {
    return IconButton.filled(
      onPressed: action, 
      icon: Icon(icon),
      style: IconButton.styleFrom(backgroundColor: const Color(0xFFB34D3D)),
    );
  }

  Widget _buildAddButton() {
    return Container(
      width: double.infinity,
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 25),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFB34D3D),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 10,
        ),
        onPressed: () {
          for(int i=0; i<qty; i++) { widget.onAddToCart(widget.item); }
          Navigator.pop(context);
        },
        icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
        label: const Text("Masukkan ke Keranjang", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}