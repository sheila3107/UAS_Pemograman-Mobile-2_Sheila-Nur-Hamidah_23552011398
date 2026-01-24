import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartPage extends StatefulWidget {
  final List<Map<String, dynamic>> cart;
  const CartPage({super.key, required this.cart});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _nameCtrl = TextEditingController();
  final _tableCtrl = TextEditingController(); // Menggunakan controller untuk teks meja
  bool _isLoading = false;
  
  List<Map<String, dynamic>> groupedCart = [];

  @override
  void initState() {
    super.initState();
    _groupCartItems();
  }

  void _groupCartItems() {
    Map<String, Map<String, dynamic>> tempGroup = {};

    for (var item in widget.cart) {
      String title = item['title'];
      if (tempGroup.containsKey(title)) {
        tempGroup[title]!['qty'] += 1;
      } else {
        tempGroup[title] = {
          'title': item['title'],
          'price': item['price'],
          'image_url': item['image_url'],
          'qty': 1,
        };
      }
    }
    setState(() {
      groupedCart = tempGroup.values.toList();
    });
  }

  int get totalHarga => groupedCart.fold(0, (sum, item) => sum + ((item['price'] as int) * (item['qty'] as int)));

  void _updateQty(int index, int delta) {
    setState(() {
      groupedCart[index]['qty'] += delta;
      if (groupedCart[index]['qty'] <= 0) {
        groupedCart.removeAt(index);
      }
    });
  }

  Future<void> prosesCheckout() async {
    // Validasi input
    if (_nameCtrl.text.isEmpty || _tableCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama dan Nomor Meja wajib diisi!")),
      );
      return;
    }

    if (groupedCart.isEmpty) return;

    setState(() => _isLoading = true);
    final supabase = Supabase.instance.client;

    try {
      for (var item in groupedCart) {
        // PERBAIKAN: Menggunakan kolom 'nama' dan 'nomor_meja'
        await supabase.from('transaksi').insert({
          'nama': _nameCtrl.text, // Mengganti user_email jadi nama
          'menu_title': item['title'],
          'total_price': item['price'] * item['qty'],
          'nomor_meja': _tableCtrl.text, // Mengambil dari TextField
          'quantity': item['qty'],
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      _showSuccess();
    } catch (e) {
      // Menampilkan error detail untuk debug
      print("Error Supabase: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal Simpan: Pastikan kolom 'nama' & 'nomor_meja' ada di DB"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccess() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (c) => Container(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 15),
            const Text("PESANAN BERHASIL", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text("Silahkan cek di menu History Saya", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB34D3D)),
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                child: const Text("KEMBALI KE MENU", style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: const Text("Konfirmasi Pesanan", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: groupedCart.isEmpty
                ? const Center(child: Text("Keranjang kosong"))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: groupedCart.length,
                    itemBuilder: (context, index) {
                      final item = groupedCart[index];
                      return _itemCard(item, index);
                    },
                  ),
          ),
          _buildBottomForm(),
        ],
      ),
    );
  }

  Widget _itemCard(Map<String, dynamic> item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(item['image_url'], width: 60, height: 60, fit: BoxFit.cover, 
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.fastfood, size: 60)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                Text("Rp ${item['price']}", style: const TextStyle(color: Color(0xFFB34D3D))),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => _updateQty(index, -1),
                icon: const Icon(Icons.remove_circle_outline, size: 20),
              ),
              Text("${item['qty']}", style: const TextStyle(fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => _updateQty(index, 1),
                icon: const Icon(Icons.add_circle_outline, color: Color(0xFFB34D3D), size: 20),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildBottomForm() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: "Nama Pemesan",
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 10),
          // PERBAIKAN: Mengganti Dropdown jadi TextField biasa (Teks)
          TextField(
            controller: _tableCtrl,
            keyboardType: TextInputType.number, // Memunculkan keyboard angka
            decoration: const InputDecoration(
              labelText: "Nomor Meja",
              prefixIcon: Icon(Icons.table_restaurant),
              hintText: "Contoh: 12",
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Bayar", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text("Rp $totalHarga", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFFB34D3D))),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB34D3D),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: _isLoading ? null : prosesCheckout,
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : const Text("ORDER SEKARANG", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}