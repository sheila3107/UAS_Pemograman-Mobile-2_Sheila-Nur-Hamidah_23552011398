import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final supabase = Supabase.instance.client;
  
  // Ambil email user yang sedang login
  final String? currentUserEmail = FirebaseAuth.instance.currentUser?.email;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F2),
      appBar: AppBar(
        title: const Text("RIWAYAT SAYA", 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        centerTitle: true,
        backgroundColor: const Color(0xFFB34D3D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Pesanan Menu", icon: Icon(Icons.restaurant_menu)),
            Tab(text: "Reservasi Meja", icon: Icon(Icons.table_bar)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMenuHistory(), 
          _buildTableHistory(),
        ],
      ),
    );
  }

  // --- TAB 1: RIWAYAT PESANAN MENU ---
  Widget _buildMenuHistory() {
    // TIPS: Jika data tetap tidak muncul, hapus baris .eq(...) di bawah untuk melihat semua data
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase
          .from('transaksi')
          .stream(primaryKey: ['id'])
          // .eq('user_email', currentUserEmail ?? '') // Aktifkan jika input di cart.dart pake EMAIL asli
          .order('created_at', ascending: false),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFB34D3D)));
        }
        
        final data = snapshot.data ?? [];
        if (data.isEmpty) return _buildEmptyState();

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];
            return _buildCard(
              title: item['menu_title'] ?? 'Menu',
              subtitle: "Meja: ${item['nomor_me_ja'] ?? item['nomor_meja']}", // Menangani typo kolom
              trailing: "Rp ${item['total_price']}",
              date: item['created_at'].toString().split('T')[0],
              icon: Icons.fastfood_rounded,
            );
          },
        );
      },
    );
  }

  // --- TAB 2: RIWAYAT RESERVASI MEJA ---
  Widget _buildTableHistory() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase
          .from('reservasi')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFB34D3D)));
        }
        
        final data = snapshot.data ?? [];
        if (data.isEmpty) return _buildEmptyState();

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];
            return _buildCard(
              title: item['table_name'] ?? 'Reservasi Meja',
              subtitle: "Atas Nama: ${item['name'] ?? 'Pelanggan'}",
              trailing: "Confirmed",
              date: item['created_at'].toString().split('T')[0],
              icon: Icons.event_seat_rounded,
              isStatus: true,
            );
          },
        );
      },
    );
  }

  Widget _buildCard({
    required String title, 
    required String subtitle, 
    required String trailing, 
    required String date, 
    required IconData icon,
    bool isStatus = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03), 
            blurRadius: 10, 
            offset: const Offset(0, 5)
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 50, width: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFB34D3D).withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: const Color(0xFFB34D3D)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const SizedBox(height: 4),
                Text(date, 
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 11, fontWeight: FontWeight.w500)
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          isStatus 
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(10)),
                child: Text(trailing, style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
              )
            : Text(trailing, style: const TextStyle(color: Color(0xFFB34D3D), fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 15),
          const Text("Belum ada riwayat nih...", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}