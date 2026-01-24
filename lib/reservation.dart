import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReservationPage extends StatefulWidget {
  const ReservationPage({super.key});

  @override
  State<ReservationPage> createState() => _ReservationPageState();
}

class _ReservationPageState extends State<ReservationPage> {
  final TextEditingController nameController = TextEditingController();
  String? selectedTable;
  bool isLoading = false;

  final List<String> tables = [
    "Meja 1 (Window Side)",
    "Meja 2 (Family Area)",
    "Meja 3 (VIP Room)",
    "Meja 4 (Outdoor)",
  ];

  Future<void> bookNow() async {
    if (nameController.text.isEmpty || selectedTable == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Isi nama dan pilih meja dulu, Bos!")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      
      // Mengirim data ke tabel 'reservasi'
      await supabase.from('reservasi').insert({
        'name': nameController.text,
        'table_name': selectedTable,
        // Jika tidak pakai auth, kita set Guest saja
        'user_email': 'Guest', 
      });

      if (mounted) {
        _showSuccessDialog();
      }
    } catch (e) {
      debugPrint("Error detail: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal: Pastikan RLS di Supabase sudah dimatikan!"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 20),
            const Text("BERHASIL!", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            const SizedBox(height: 10),
            const Text("Meja kamu sudah dipesan. Silahkan datang tepat waktu!", textAlign: TextAlign.center),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB34D3D),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  Navigator.pop(context); // Tutup dialog
                  Navigator.pop(context); // Kembali ke halaman sebelumnya
                },
                child: const Text("OKE", style: TextStyle(color: Colors.white)),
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
      backgroundColor: const Color(0xFFF8F5F2),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Stack(
              children: [
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFB34D3D),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(50)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text("RESERVE A TABLE", 
                        style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      Text("Nikmati momen spesialmu di FoodZone", style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                SafeArea(
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Form Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Nama Lengkap", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        hintText: "Contoh: Sheila",
                        prefixIcon: Icon(Icons.person_outline, color: Color(0xFFB34D3D)),
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text("Pilih Meja", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                    DropdownButtonFormField<String>(
                      value: selectedTable,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.restaurant_outlined, color: Color(0xFFB34D3D)),
                      ),
                      hint: const Text("Pilih lokasi meja"),
                      items: tables.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() => selectedTable = v),
                    ),
                    const SizedBox(height: 50),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB34D3D),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        onPressed: isLoading ? null : bookNow,
                        child: isLoading 
                          ? const CircularProgressIndicator(color: Colors.white) 
                          : const Text("BOOK NOW", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}