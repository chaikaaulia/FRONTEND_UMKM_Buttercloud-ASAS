import 'package:flutter/material.dart';
import '../main.dart';
import '../server/api_service.dart';
import '../widget.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();
  final nama = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;

  Future<void> daftar() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final hasil = await ApiService.register(
        nama.text.trim(),
        email.text.trim(),
        password.text,
      );

      if (!mounted) return;

      if (hasil['success'] == true) {
        tampilPesan(context, 'Register berhasil, silakan login');
        Navigator.pop(context);
      } else {
        tampilPesan(
          context,
          hasil['message'] ?? 'Register gagal',
          berhasil: false,
        );
        setState(() => loading = false);
      }
    } catch (e) {
      if (!mounted) return;

      tampilPesan(context, 'Tidak bisa terhubung ke server', berhasil: false);
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                // gambar (satu-satunya tambahan)
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset('assets/Buttercloud.png', width: 90),
                ),

                const SizedBox(height: 14),

                const Text(
                  'Buat Akun',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: espresso,
                  ),
                ),

                const Text('Daftar dulu, lalu pilih donat kesukaanmu'),

                const SizedBox(height: 24),

                KolomInput(
                  controller: nama,
                  label: 'Nama lengkap',
                  ikon: Icons.person,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                ),

                const SizedBox(height: 14),

                KolomInput(
                  controller: email,
                  label: 'Email',
                  ikon: Icons.email,
                  jenisKeyboard: TextInputType.emailAddress,
                  validator: (v) => v == null || !v.contains('@')
                      ? 'Email tidak valid'
                      : null,
                ),

                const SizedBox(height: 14),

                KolomInput(
                  controller: password,
                  label: 'Password',
                  ikon: Icons.lock,
                  sembunyikan: true,
                  validator: (v) => v == null || v.length < 6
                      ? 'Password minimal 6 karakter'
                      : null,
                ),

                const SizedBox(height: 24),

                TombolUtama(teks: 'Daftar', loading: loading, onTekan: daftar),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
