import 'package:flutter/material.dart';
import 'pages/login_page.dart';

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
      home: const LoginPage(),
    );
  }
}
