import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Buat Auth
import 'package:supabase_flutter/supabase_flutter.dart'; // Buat Database
import 'login.dart';

void main() async {
  // 1. Inisialisasi binding Flutter (Wajib untuk async main)
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inisialisasi Firebase (Gunakan config yang sudah lu punya)
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDLMhd6V6XqjT_RSg4jeHgX8ExWR4poZrI",
      authDomain: "foodzone-6e032.firebaseapp.com",
      projectId: "foodzone-6e032",
      storageBucket: "foodzone-6e032.firebasestorage.app",
      messagingSenderId: "461387110511",
      appId: "1:461387110511:web:cf57c21c526ba29877d59a",
      measurementId: "G-SWKCJKVXY1",
    ),
  );

  // 3. Inisialisasi Supabase
  // Ganti URL dan ANON KEY dengan yang lu dapet dari Dashboard Supabase lu
  await Supabase.initialize(
    url: 'https://hjkiabnkgbzkxqmarroe.supabase.co', // GANTI PAKE URL PROYEK LU
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imhqa2lhYm5rZ2J6a3hxbWFycm9lIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg5MjUzNDYsImV4cCI6MjA4NDUwMTM0Nn0.7RrVBxp7SulSEzCdLU-CiWk78KqqnmL4ZStTHXn4vJo', // GANTI PAKE ANON KEY LU
  );

  runApp(const FoodApp());
}

class FoodApp extends StatelessWidget {
  const FoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FoodZone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB34D3D),
          primary: const Color(0xFFB34D3D),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF212121)),
        ),
      ),
      // Mulai dari halaman Login
      home: const LoginPage(), 
    );
  }
}