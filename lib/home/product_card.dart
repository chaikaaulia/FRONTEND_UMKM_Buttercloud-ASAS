import 'package:flutter/material.dart';

import '../main.dart';
import '../widget.dart';
import '../pages/keranjang_page.dart';
import '../pages/detail_page.dart';

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;

  final Map<int, int> jumlahProduk;

  final Function(Map<String, dynamic>) onTambah;
  final Function(Map<String, dynamic>) onKurangi;

  const ProductCard({
    super.key,
    required this.product,
    required this.jumlahProduk,
    required this.onTambah,
    required this.onKurangi,
  });

  void bukaDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailPage(produk: product)),
    );
  }

  // [BARU] masukkan ke keranjang
  void masukKeranjang(BuildContext context, int jumlah) {
    final ditambah = keranjang.tambah(product, jumlah);

    // kembalikan pilihan jumlah di kartu ke 0
    for (var i = 0; i < jumlah; i++) {
      onKurangi(product);
    }

    if (ditambah > 0) {
      tampilPesan(context, '${keTeks(product['name'])} masuk keranjang');
    } else {
      tampilPesan(
        context,
        'Jumlah di keranjang sudah mencapai stok',
        berhasil: false,
      );
    }
  }

  String hargaProduk(dynamic harga) {
    if (harga == null) {
      return 'Rp0';
    }

    String teks = harga.toString().trim();

    // Kalau dari API berbentuk 15000.00
    // atau 15000.50, ambil bagian sebelum titik.
    if (teks.contains('.')) {
      teks = teks.split('.').first;
    }

    // Kalau ada koma desimal, ambil bagian sebelum koma.
    if (teks.contains(',')) {
      teks = teks.split(',').first;
    }

    // Bersihkan karakter selain angka.
    teks = teks.replaceAll(RegExp(r'[^0-9]'), '');

    if (teks.isEmpty) {
      return 'Rp0';
    }

    final angka = int.tryParse(teks) ?? 0;
    final hasil = StringBuffer();

    final angkaTeks = angka.toString();

    for (var i = 0; i < angkaTeks.length; i++) {
      if (i > 0 && (angkaTeks.length - i) % 3 == 0) {
        hasil.write('.');
      }

      hasil.write(angkaTeks[i]);
    }

    return 'Rp$hasil';
  }

  @override
  Widget build(BuildContext context) {
    final stok = keInt(product['stock']);

    final idProduk = keInt(product['id']);

    final jumlah = jumlahProduk[idProduk] ?? 0;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          bukaDetail(context);
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // GAMBAR
              SizedBox(
                width: double.infinity,
                height: 130,
                child: GambarDonat(
                  url: keTeks(product['image_url']),
                  radius: 16,
                ),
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
                style: const TextStyle(fontSize: 12, color: camel),
              ),

              const SizedBox(height: 5),

              // HARGA
              Text(
                hargaProduk(product['price']),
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

              // QUANTITY + PESAN
              if (jumlah == 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: stok > 0
                          ? () {
                              onTambah(product);
                            }
                          : null,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: stok > 0 ? cocoa : camel,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // - JUMLAH +
                    Container(
                      height: 32,
                      decoration: BoxDecoration(
                        color: cocoa,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // MINUS
                          GestureDetector(
                            onTap: () {
                              onKurangi(product);
                            },
                            child: const SizedBox(
                              width: 30,
                              height: 32,
                              child: Icon(
                                Icons.remove,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),

                          // JUMLAH
                          SizedBox(
                            width: 28,
                            height: 32,
                            child: Center(
                              child: Text(
                                '$jumlah',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),

                          // PLUS
                          GestureDetector(
                            onTap: jumlah < stok
                                ? () {
                                    onTambah(product);
                                  }
                                : null,
                            child: SizedBox(
                              width: 30,
                              height: 32,
                              child: Icon(
                                Icons.add,
                                color: jumlah < stok ? Colors.white : camel,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 6),

                    // MASUK KERANJANG
                    SizedBox(
                      height: 32,
                      width: 40,
                      child: ElevatedButton(
                        onPressed: stok > 0
                            ? () {
                                masukKeranjang(context, jumlah);
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cocoa,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        child: const Icon(Icons.add_shopping_cart, size: 18),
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
