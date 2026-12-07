import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../server/api_service.dart';
import '../widget.dart';
import 'category_button.dart';
import 'detail_page.dart';
import 'order_page.dart';
import 'product_form_page.dart';
import 'profile_page.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  int tabAktif = 0;

  void ubahTab(int index) {
    setState(() => tabAktif = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: tabAktif,
        children: [
          _KelolaProdukPage(onProfile: () => ubahTab(2)),
          const OrdersPage(admin: true),
          ProfilePage(onProduk: () => ubahTab(0), onPesanan: () => ubahTab(1)),
        ],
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
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Produk',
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

// =====================================================
// TAB KELOLA PRODUK
// =====================================================

class _KelolaProdukPage extends StatefulWidget {
  final VoidCallback onProfile;

  const _KelolaProdukPage({required this.onProfile});

  @override
  State<_KelolaProdukPage> createState() => _KelolaProdukPageState();
}

class _KelolaProdukPageState extends State<_KelolaProdukPage> {
  List<dynamic> produk = [];
  bool loading = true;

  String name = '';
  String kategoriAktif = 'Semua';
  String kataCari = '';

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    muatNama();
    muatProduk();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> muatNama() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      name = prefs.getString('name') ?? 'Admin';
    });
  }

  Future<void> muatProduk() async {
    try {
      final data = await ApiService.getProducts();

      if (!mounted) return;

      setState(() {
        produk = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      tampilPesan(context, 'Gagal mengambil produk', berhasil: false);
    }
  }

  List<String> get daftarKategori {
    final hasil = <String>{'Semua'};

    for (final p in produk) {
      final kategori = p['category_name'];

      if (kategori != null && kategori.toString().trim().isNotEmpty) {
        hasil.add(kategori.toString().trim());
      }
    }

    return hasil.toList();
  }

  List<dynamic> get produkTampil {
    final kategoriDipilih = kategoriAktif.trim().toLowerCase();
    final pencarian = kataCari.trim().toLowerCase();

    return produk.where((p) {
      final kategoriProduk =
          p['category_name']?.toString().trim().toLowerCase() ?? '';

      final namaProduk = p['name']?.toString().trim().toLowerCase() ?? '';

      final cocokKategori =
          kategoriDipilih == 'semua' || kategoriProduk == kategoriDipilih;

      final cocokPencarian =
          pencarian.isEmpty ||
          namaProduk.contains(pencarian) ||
          kategoriProduk.contains(pencarian);

      return cocokKategori && cocokPencarian;
    }).toList();
  }

  Future<void> bukaForm({Map<String, dynamic>? data}) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ProductFormPage(produk: data)),
    );

    if (berhasil == true) {
      await muatProduk();
    }
  }

  void bukaDetail(Map<String, dynamic> data) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailPage(produk: data, admin: true)),
    );
  }

  Future<void> hapusProduk(Map<String, dynamic> data) async {
    final hapus = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus produk'),
        content: Text('Hapus "${keTeks(data['name'])}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus', style: TextStyle(color: merah)),
          ),
        ],
      ),
    );

    if (hapus != true) return;

    try {
      final hasil = await ApiService.deleteProduct(keInt(data['id']));

      if (!mounted) return;

      tampilPesan(
        context,
        hasil['message'] ?? 'Produk dihapus',
        berhasil: hasil['success'] == true,
      );

      if (hasil['success'] == true) {
        await muatProduk();
      }
    } catch (e) {
      if (!mounted) return;

      tampilPesan(context, 'Gagal menghapus produk', berhasil: false);
    }
  }

  Widget searchBox() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: khaki),
      ),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          setState(() {
            kataCari = value;
          });
        },
        decoration: const InputDecoration(
          hintText: 'Cari donat...',
          hintStyle: TextStyle(color: camel, fontSize: 13),
          prefixIcon: Icon(Icons.search, color: cocoa, size: 21),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget banner() {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: cocoa,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.only(left: 18, top: 18, bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    'Buttercloud',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Kelola menu donat dengan mudah.',
                    style: TextStyle(color: linen, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(55),
                bottomLeft: Radius.circular(55),
              ),
              child: Image.asset(
                'assets/Buttercloud.png',
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.white,
                      size: 40,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget judulBagian(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: espresso,
              ),
            ),
          ),
          Text(
            '${produkTampil.length} produk',
            style: const TextStyle(color: camel, fontSize: 13),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftar = produkTampil;

    return Scaffold(
      backgroundColor: linen,
      floatingActionButton: FloatingActionButton(
        onPressed: () => bukaForm(),
        backgroundColor: cocoa,
        foregroundColor: Colors.white,
        tooltip: 'Tambah produk',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator(color: cocoa))
            : RefreshIndicator(
                color: cocoa,
                onRefresh: muatProduk,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 90),
                  children: [
                    // HEADER
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Halo, $name',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                  color: espresso,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Kelola donat di tokomu hari ini.',
                                style: TextStyle(color: cocoa, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: widget.onProfile,
                          child: const CircleAvatar(
                            radius: 23,
                            backgroundColor: khaki,
                            child: Icon(Icons.person, color: cocoa),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    banner(),

                    const SizedBox(height: 16),

                    searchBox(),

                    const SizedBox(height: 20),

                    const Text(
                      'Kategori',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: espresso,
                      ),
                    ),

                    const SizedBox(height: 11),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: daftarKategori.map((kategori) {
                          return CategoryButton(
                            text: kategori,
                            aktif:
                                kategoriAktif.trim().toLowerCase() ==
                                kategori.trim().toLowerCase(),
                            onTap: () {
                              setState(() {
                                kategoriAktif = kategori;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 22),

                    judulBagian('Menu Donat'),

                    const SizedBox(height: 12),

                    if (daftar.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30),
                          child: Text(
                            'Belum ada donat. Tekan tombol + untuk menambah.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: camel),
                          ),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: daftar.length,
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 280,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.75,
                            ),
                        itemBuilder: (context, index) {
                          final data = Map<String, dynamic>.from(
                            daftar[index] as Map,
                          );

                          return _AdminProductCard(
                            product: data,
                            onDetail: () => bukaDetail(data),
                            onEdit: () => bukaForm(data: data),
                            onHapus: () => hapusProduk(data),
                          );
                        },
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

// =====================================================
// KARTU PRODUK ADMIN
// =====================================================

class _AdminProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onDetail;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  const _AdminProductCard({
    required this.product,
    required this.onDetail,
    required this.onEdit,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final stok = keInt(product['stock']);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onDetail,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // GAMBAR
              SizedBox(
                width: double.infinity,
                height: 130,
                child: GambarDonat(url: ambilGambar(product), radius: 16),
              ),

              const SizedBox(height: 9),

              // NAMA
              Text(
                keTeks(product['name']),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: espresso,
                ),
              ),

              const SizedBox(height: 3),

              // KATEGORI
              Text(
                keTeks(product['category_name']),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: camel),
              ),

              const SizedBox(height: 5),

              // HARGA
              Text(
                rupiah(product['price']),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: cocoa,
                ),
              ),

              const SizedBox(height: 3),

              // STOK
              Text(
                stok > 0 ? 'Stok $stok' : 'Stok habis',
                style: TextStyle(fontSize: 11, color: stok > 0 ? hijau : merah),
              ),

              const SizedBox(height: 8),

              // EDIT DAN HAPUS
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 32,
                      child: ElevatedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit, size: 14),
                        label: const Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cocoa,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 6),

                  SizedBox(
                    width: 32,
                    height: 32,
                    child: IconButton(
                      onPressed: onHapus,
                      tooltip: 'Hapus produk',
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.delete_outline, size: 18),
                      color: merah,
                      style: IconButton.styleFrom(
                        backgroundColor: merah.withValues(alpha: 0.12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
