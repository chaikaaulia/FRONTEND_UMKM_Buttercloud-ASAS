import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import 'keranjang_page.dart';
import 'login_page.dart';

// =====================================================
// HALAMAN PROFIL (SATU FILE UNTUK ADMIN & CUSTOMER)
// Isi menu otomatis menyesuaikan 'role' yang tersimpan
// saat login (admin / customer).
// =====================================================
class ProfilePage extends StatefulWidget {
  // Admin  -> "Kelola Produk"
  final VoidCallback? onProduk;

  // Admin  -> "Kelola Pesanan"
  // Customer -> "Pesanan Saya"
  final VoidCallback? onPesanan;

  const ProfilePage({super.key, this.onProduk, this.onPesanan});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String name = '';
  String email = '';
  String role = '';
  bool loading = true;

  bool get isAdmin => role.toLowerCase() == 'admin';

  @override
  void initState() {
    super.initState();
    muatProfil();
  }

  Future<void> muatProfil() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      role = prefs.getString('role') ?? 'customer';
      name =
          prefs.getString('name') ?? (role == 'admin' ? 'Admin' : 'Pelanggan');
      email = prefs.getString('email') ?? '-';
      loading = false;
    });
  }

  Future<void> konfirmasiLogout() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Keluar dari akun?',
          style: TextStyle(color: espresso, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Kamu perlu login lagi untuk memakai aplikasi.',
          style: TextStyle(color: cocoa),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: cocoa)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: merah),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      await logout();
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    // hapus data login saja; catatan metode pembayaran &
    // tanggal selesai (kunci "order_...") tetap disimpan
    for (final k in prefs.getKeys().toList()) {
      if (!k.startsWith('order_')) {
        await prefs.remove(k);
      }
    }

    // keranjang hanya dipakai customer
    keranjang.kosongkan();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: cocoa));
    }

    return Scaffold(
      backgroundColor: linen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          children: [
            _kepalaProfil(),

            const SizedBox(height: 26),

            _judulBagian('MENU'),

            _kartuMenu(
              children: [
                if (isAdmin) ...[
                  _MenuTile(
                    icon: Icons.inventory_2_outlined,
                    judul: 'Kelola Produk',
                    subjudul: 'Tambah, edit, dan hapus donat',
                    onTap: widget.onProduk,
                  ),
                  const _Pemisah(),
                  _MenuTile(
                    icon: Icons.receipt_long_outlined,
                    judul: 'Kelola Pesanan',
                    subjudul: 'Lihat dan update status pesanan',
                    onTap: widget.onPesanan,
                  ),
                ] else
                  _MenuTile(
                    icon: Icons.receipt_long_outlined,
                    judul: 'Pesanan Saya',
                    subjudul: 'Lihat riwayat dan status pesanan',
                    onTap: widget.onPesanan,
                  ),
              ],
            ),

            const SizedBox(height: 22),

            _judulBagian('AKUN'),

            _kartuMenu(
              children: [
                _MenuTile(
                  icon: Icons.logout,
                  judul: 'Keluar',
                  subjudul: 'Keluar dari akun ini',
                  warna: merah,
                  tampilPanah: false,
                  onTap: konfirmasiLogout,
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Center(
              child: Text(
                'DonatKu',
                style: TextStyle(
                  color: camel,
                  fontSize: 12,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- kepala profil: avatar, nama, email, role ----------
  Widget _kepalaProfil() {
    final huruf = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: espresso.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: khaki, width: 2),
            ),
            child: CircleAvatar(
              radius: 42,
              backgroundColor: khaki,
              child: Text(
                huruf,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: espresso,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: espresso,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            email,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: cocoa, fontSize: 14),
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: isAdmin ? cocoa : khaki,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isAdmin ? Icons.verified_user_outlined : Icons.person_outline,
                  size: 15,
                  color: isAdmin ? Colors.white : espresso,
                ),
                const SizedBox(width: 6),
                Text(
                  isAdmin ? 'Admin' : 'Pelanggan',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isAdmin ? Colors.white : espresso,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _judulBagian(String teks) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, bottom: 10),
      child: Text(
        teks,
        style: const TextStyle(
          color: camel,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.3,
        ),
      ),
    );
  }

  Widget _kartuMenu({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

// ---------- satu baris menu ----------
class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String subjudul;
  final Color warna;
  final bool tampilPanah;
  final VoidCallback? onTap;

  const _MenuTile({
    required this.icon,
    required this.judul,
    required this.subjudul,
    this.warna = espresso,
    this.tampilPanah = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final warnaIkon = warna == merah ? merah : cocoa;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: warna == merah
                    ? merah.withValues(alpha: 0.10)
                    : khaki.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: warnaIkon, size: 22),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: warna,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subjudul,
                    style: const TextStyle(fontSize: 12.5, color: cocoa),
                  ),
                ],
              ),
            ),

            if (tampilPanah)
              const Icon(Icons.arrow_forward_ios, size: 15, color: camel),
          ],
        ),
      ),
    );
  }
}

class _Pemisah extends StatelessWidget {
  const _Pemisah();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 72,
      endIndent: 16,
      color: khaki.withValues(alpha: 0.5),
    );
  }
}
