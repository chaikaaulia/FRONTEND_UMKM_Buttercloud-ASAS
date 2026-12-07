import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../server/api_service.dart';
import '../widget.dart';
import 'admin_page.dart';
import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final hasil = await ApiService.login(email.text.trim(), password.text);

      if (!mounted) return;

      if (hasil['success'] == true) {
        final user = hasil['data']['user'];

        final role = user['role'].toString().toLowerCase();

        // Memeriksa role akun
        if (role != 'admin' && role != 'customer') {
          tampilPesan(context, 'Role akun tidak dikenali', berhasil: false);
          return;
        }

        // Menyimpan data login
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString('token', hasil['data']['token'].toString());

        await prefs.setString('name', user['name'].toString());

        await prefs.setString('email', user['email'].toString());

        await prefs.setString('role', role);

        if (!mounted) return;

        // Mengarahkan sesuai role akun
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) {
              if (role == 'admin') {
                return const AdminPage();
              }

              return const HomePage();
            },
          ),
          (route) => false,
        );
      } else {
        tampilPesan(
          context,
          hasil['message'] ?? 'Login gagal',
          berhasil: false,
        );
      }
    } catch (e) {
      if (!mounted) return;

      tampilPesan(context, 'Terjadi kesalahan: $e', berhasil: false);
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: linen,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 35,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Gambar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.asset(
                            'assets/Buttercloud.png',
                            width: 90,
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Judul
                        const Text(
                          'Selamat Datang',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: espresso,
                          ),
                        ),

                        const SizedBox(height: 4),

                        // Subtitle
                        const Text(
                          'Masuk untuk memesan donat favoritmu',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: cocoa),
                        ),

                        const SizedBox(height: 20),

                        // Form Login
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                          decoration: BoxDecoration(
                            color: khaki.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Form(
                            key: formKey,
                            child: Column(
                              children: [
                                KolomInput(
                                  controller: email,
                                  label: 'Email',
                                  ikon: Icons.email_outlined,
                                  jenisKeyboard: TextInputType.emailAddress,
                                  validator: (v) =>
                                      v == null || v.trim().isEmpty
                                      ? 'Email wajib diisi'
                                      : null,
                                ),

                                const SizedBox(height: 20),

                                KolomInput(
                                  controller: password,
                                  label: 'Password',
                                  ikon: Icons.lock_outline,
                                  sembunyikan: true,
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Password wajib diisi'
                                      : null,
                                ),

                                const SizedBox(height: 20),

                                TombolUtama(
                                  teks: 'Masuk',
                                  loading: loading,
                                  onTekan: login,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 6),

                        // Daftar akun
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterPage(),
                              ),
                            );
                          },
                          child: const Text(
                            'Belum punya akun? Daftar',
                            style: TextStyle(fontSize: 12, color: cocoa),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
