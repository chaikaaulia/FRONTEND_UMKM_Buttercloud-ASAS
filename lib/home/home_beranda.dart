import 'package:flutter/material.dart';

import '../main.dart';
import './product_card.dart';
import '../pages/category_button.dart';
import '../pages/keranjang_page.dart';
import '../pages/cart_page.dart';
import '../widget.dart';

class HomeBeranda extends StatelessWidget {
  final bool loading;
  final String name;

  final List<dynamic> products;
  final List<dynamic> produkTampil;
  final List<String> daftarKategori;

  final String kategoriAktif;

  final TextEditingController searchController;

  final Function(String) onSearch;
  final Function(String) onKategori;

  final VoidCallback onMenu;
  final VoidCallback onProfile;

  final Map<int, int> jumlahProduk;

  final Function(Map<String, dynamic>) onTambah;
  final Function(Map<String, dynamic>) onKurangi;

  final Future<void> Function() onRefreshProducts;
  final VoidCallback onResetJumlah;

  const HomeBeranda({
    super.key,
    required this.loading,
    required this.name,
    required this.products,
    required this.produkTampil,
    required this.daftarKategori,
    required this.kategoriAktif,
    required this.searchController,
    required this.onSearch,
    required this.onKategori,
    required this.onMenu,
    required this.onProfile,
    required this.jumlahProduk,
    required this.onTambah,
    required this.onKurangi,
    required this.onRefreshProducts,
    required this.onResetJumlah,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: cocoa));
    }

    return RefreshIndicator(
      color: cocoa,
      onRefresh: onRefreshProducts,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $name',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: espresso,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Mau makan donat apa hari ini?',
                      style: TextStyle(color: cocoa, fontSize: 14),
                    ),
                  ],
                ),
              ),
              // [BARU] keranjang
              const TombolKeranjang(),

              const SizedBox(width: 10),

              GestureDetector(
                onTap: onProfile,
                child: const CircleAvatar(
                  radius: 23,
                  backgroundColor: khaki,
                  child: Icon(Icons.person, color: cocoa),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // BANNER
          Container(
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
                    padding: const EdgeInsets.only(
                      left: 18,
                      top: 18,
                      bottom: 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Buttercloud',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Donat fresh dengan rasa favoritmu.',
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
          ),

          const SizedBox(height: 16),

          // SEARCH
          searchBox(controller: searchController, onChanged: onSearch),

          const SizedBox(height: 24),

          // KATEGORI
          sectionTitle('Kategori', onMenu),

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
                    onKategori(kategori);
                  },
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 25),

          // MENU DONAT
          sectionTitle('Menu Donat', onMenu),

          const SizedBox(height: 12),

          if (produkTampil.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'Donat yang kamu cari belum tersedia.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: camel),
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: produkTampil.length > 4 ? 4 : produkTampil.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 14,
                // [PERBAIKAN] tinggi kartu tetap, tidak lagi memanjang
                mainAxisExtent: 295,
              ),
              itemBuilder: (context, index) {
                final product = produkTampil[index];

                return ProductCard(
                  product: product,
                  jumlahProduk: jumlahProduk,
                  onTambah: onTambah,
                  onKurangi: onKurangi,
                );
              },
            ),

          const SizedBox(height: 20),

          // MASUKKAN PILIHAN KE KERANJANG
          if (jumlahProduk.isNotEmpty)
            TombolUtama(
              teks: 'Masukkan ke Keranjang',
              onTekan: () {
                final masuk = tambahBanyak(products, jumlahProduk);

                onResetJumlah();

                tampilPesan(
                  context,
                  masuk > 0
                      ? '$masuk donat masuk keranjang'
                      : 'Jumlah di keranjang sudah mencapai stok',
                  berhasil: masuk > 0,
                );
              },
            ),
        ],
      ),
    );
  }

  Widget searchBox({
    required TextEditingController controller,
    required Function(String) onChanged,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: khaki),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: const InputDecoration(
          hintText: 'Cari donat...',
          hintStyle: TextStyle(color: camel, fontSize: 13),
          prefixIcon: Icon(Icons.search, color: cocoa, size: 21),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget sectionTitle(String title, VoidCallback onSeeAll) {
    return Row(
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
        TextButton(
          onPressed: onSeeAll,
          child: const Text('Lihat semua', style: TextStyle(color: camel)),
        ),
      ],
    );
  }
}
