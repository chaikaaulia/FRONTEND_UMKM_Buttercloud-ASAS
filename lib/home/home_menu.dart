import 'package:flutter/material.dart';

import '../main.dart';
import 'product_card.dart';
import '../pages/category_button.dart';
import '../pages/keranjang_page.dart';
import '../pages/cart_page.dart';
import '../widget.dart';

class HomeMenu extends StatelessWidget {
  final bool loading;

  final List<dynamic> products;
  final List<dynamic> produkTampil;
  final List<String> daftarKategori;

  final String kategoriAktif;

  final TextEditingController searchController;

  final Function(String) onSearch;
  final Function(String) onKategori;

  final Map<int, int> jumlahProduk;

  final Function(Map<String, dynamic>) onTambah;
  final Function(Map<String, dynamic>) onKurangi;

  final Future<void> Function() onRefreshProducts;
  final VoidCallback onResetJumlah;

  const HomeMenu({
    super.key,
    required this.loading,
    required this.products,
    required this.produkTampil,
    required this.daftarKategori,
    required this.kategoriAktif,
    required this.searchController,
    required this.onSearch,
    required this.onKategori,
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
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),

        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Menu Donat',

                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: espresso,
                  ),
                ),
              ),

              // [BARU] keranjang
              const TombolKeranjang(),
            ],
          ),

          const SizedBox(height: 5),

          const Text('Pilih donat favoritmu.', style: TextStyle(color: cocoa)),

          const SizedBox(height: 16),

          Container(
            height: 48,

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: khaki),
            ),

            child: TextField(
              controller: searchController,

              onChanged: onSearch,

              decoration: const InputDecoration(
                hintText: 'Cari donat...',

                hintStyle: TextStyle(color: camel, fontSize: 13),

                prefixIcon: Icon(Icons.search, color: cocoa, size: 21),

                border: InputBorder.none,

                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          const SizedBox(height: 18),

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

          const SizedBox(height: 22),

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

              itemCount: produkTampil.length,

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
}
