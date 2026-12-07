import 'package:flutter/material.dart';

import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/admin_page.dart';
import 'server/api_service.dart';

const Color linen = Color(0xFFF5F1EA);
const Color khaki = Color(0xFFD7C9B8);
const Color camel = Color(0xFFB2967D);
const Color cocoa = Color(0xFF7D5A44);
const Color espresso = Color(0xFF4A342A);
const Color hijau = Color(0xFF4C7A57);
const Color merah = Color(0xFFB94A48);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DonatKu',

      theme: ThemeData(
        scaffoldBackgroundColor: linen,
        colorScheme: ColorScheme.fromSeed(seedColor: cocoa),
        fontFamily: 'Roboto',

        appBarTheme: const AppBarTheme(
          backgroundColor: linen,
          foregroundColor: espresso,
          elevation: 0,
        ),

        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,

          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            borderSide: BorderSide(color: khaki),
          ),

          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            borderSide: BorderSide(color: khaki),
          ),

          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            borderSide: BorderSide(color: cocoa, width: 1.5),
          ),
        ),
      ),

      home: const AuthGate(),
    );
  }
}

// ==========================================
// PEMERIKSA SESI LOGIN
// ==========================================
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<Map<String, dynamic>?> periksaLogin() async {
    try {
      return await ApiService.getCurrentUser();
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: periksaLogin(),

      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: cocoa)),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginPage();
        }

        final role = user['role'].toString().toLowerCase();

        if (role == 'admin') {
          return const AdminPage();
        }

        if (role == 'customer') {
          return const HomePage();
        }

        return const LoginPage();
      },
    );
  }
}
