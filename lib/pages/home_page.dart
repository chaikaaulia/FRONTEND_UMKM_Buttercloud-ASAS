import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import './keranjang_page.dart';
import '../main.dart';
import '../server/api_service.dart';
import '../widget.dart';

import 'cart_page.dart';
import 'order_page.dart';

import '../home/home_beranda.dart';
import '../home/home_menu.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tabAktif = 0;

  List<dynamic> products = [];
  bool loading = true;

  String name = '';
  String email = '';

  String kategoriAktif = 'Semua';
  String kataCari = '';

  final TextEditingController searchController = TextEditingController();

  final Map<int, int> jumlahProduk = {};

  @override
  void initState() {
    super.initState();
    loadData();
    stokBerubah.addListener(stokDiperbarui);
  }

  // [PERBAIKAN STOK] ada pesanan baru -> ambil stok terbaru dari server
  void stokDiperbarui() {
    resetJumlahProduk();
    refreshProducts();
  }

  @override
  void dispose() {
    stokBerubah.removeListener(stokDiperbarui);
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    name = prefs.getString('name') ?? '';
    email = prefs.getString('email') ?? '';

    try {
      products = await ApiService.getProducts();
    } catch (e) {
      if (mounted) {
        tampilPesan(context, 'Gagal mengambil data donat', berhasil: false);
      }
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  // mengambil stok terbaru dari database
  Future<void> refreshProducts() async {
    try {
      final data = await ApiService.getProducts();

      if (!mounted) return;

      setState(() {
        products = data;
      });
    } catch (e) {
      if (!mounted) return;

      tampilPesan(context, 'Gagal memperbarui stok', berhasil: false);
    }
  }

  // menghapus jumlah produk yang dipilih
  void resetJumlahProduk() {
    if (!mounted) return;

    setState(() {
      jumlahProduk.clear();
    });
  }

  List<String> get daftarKategori {
    final hasil = <String>{'Semua'};

    for (final product in products) {
      final kategori = product['category_name'];

      if (kategori != null && kategori.toString().trim().isNotEmpty) {
        hasil.add(kategori.toString().trim());
      }
    }

    return hasil.toList();
  }

  List<dynamic> get produkTampil {
    final kategoriDipilih = kategoriAktif.trim().toLowerCase();

    final pencarian = kataCari.trim().toLowerCase();

    return products.where((product) {
      final kategoriProduk =
          product['category_name']?.toString().trim().toLowerCase() ?? '';

      final namaProduk = product['name']?.toString().trim().toLowerCase() ?? '';

      final cocokKategori =
          kategoriDipilih == 'semua' || kategoriProduk == kategoriDipilih;

      final cocokPencarian =
          pencarian.isEmpty ||
          namaProduk.contains(pencarian) ||
          kategoriProduk.contains(pencarian);

      return cocokKategori && cocokPencarian;
    }).toList();
  }

  void ubahTab(int index) {
    setState(() {
      tabAktif = index;
    });
  }

  void pilihKategori(String kategori) {
    setState(() {
      kategoriAktif = kategori;
    });
  }

  void cariProduk(String value) {
    setState(() {
      kataCari = value;
    });
  }

  void tambahProduk(Map<String, dynamic> product) {
    final id = keInt(product['id']);
    final stok = keInt(product['stock']);
    final jumlah = jumlahProduk[id] ?? 0;

    if (jumlah < stok) {
      setState(() {
        jumlahProduk[id] = jumlah + 1;
      });
    }
  }

  void kurangiProduk(Map<String, dynamic> product) {
    final id = keInt(product['id']);
    final jumlah = jumlahProduk[id] ?? 0;

    if (jumlah <= 1) {
      setState(() {
        jumlahProduk.remove(id);
      });
    } else {
      setState(() {
        jumlahProduk[id] = jumlah - 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: tabAktif,
          children: [
            HomeBeranda(
              loading: loading,
              name: name,
              products: products,
              produkTampil: produkTampil,
              daftarKategori: daftarKategori,
              kategoriAktif: kategoriAktif,
              searchController: searchController,
              onSearch: cariProduk,
              onKategori: pilihKategori,
              onMenu: () => ubahTab(1),
              onProfile: () => ubahTab(4),
              jumlahProduk: jumlahProduk,
              onTambah: tambahProduk,
              onKurangi: kurangiProduk,
              onRefreshProducts: refreshProducts,
              onResetJumlah: resetJumlahProduk,
            ),

            HomeMenu(
              loading: loading,
              products: products,
              produkTampil: produkTampil,
              daftarKategori: daftarKategori,
              kategoriAktif: kategoriAktif,
              searchController: searchController,
              onSearch: cariProduk,
              onKategori: pilihKategori,
              jumlahProduk: jumlahProduk,
              onTambah: tambahProduk,
              onKurangi: kurangiProduk,
              onRefreshProducts: refreshProducts,
              onResetJumlah: resetJumlahProduk,
            ),

            // [BARU] tab keranjang (muat ulang stok tiap tab berpindah)
            CartPage(
              key: ValueKey('keranjang$tabAktif'),
              sebagaiTab: true,
              onLihatMenu: () => ubahTab(1),
            ),

            OrderListView(key: ValueKey(tabAktif), admin: false),

            ProfilePage(onPesanan: () => ubahTab(3)),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tabAktif,
        onTap: ubahTab,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: cocoa,
        unselectedItemColor: camel,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        elevation: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.donut_large_outlined),
            activeIcon: Icon(Icons.donut_large),
            label: 'Menu',
          ),
          BottomNavigationBarItem(
            icon: _IkonNavKeranjang(aktif: false),
            activeIcon: _IkonNavKeranjang(aktif: true),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// Ikon keranjang di navigasi bawah, dengan angka jumlah barang
class _IkonNavKeranjang extends StatelessWidget {
  final bool aktif;

  const _IkonNavKeranjang({required this.aktif});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: keranjang,
      builder: (context, _) {
        final jumlah = keranjang.totalBarang;

        return Badge(
          isLabelVisible: jumlah > 0,
          label: Text('$jumlah'),
          backgroundColor: merah,
          child: Icon(aktif ? Icons.shopping_bag : Icons.shopping_bag_outlined),
        );
      },
    );
  }
}
