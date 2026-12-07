import 'package:flutter/material.dart';

import './keranjang_page.dart';
import '../main.dart';
import '../widget.dart';
import 'cart_page.dart';
import 'checkout_page.dart';

class DetailPage extends StatefulWidget {
  final Map<String, dynamic> produk;
  final bool admin;

  const DetailPage({super.key, required this.produk, this.admin = false});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int jumlah = 1;

  // [PERBAIKAN STOK] stok yang dipakai di halaman ini ikut berkurang
  // setelah customer berhasil memesan
  int terpesan = 0;

  int get stok => keInt(widget.produk['stock']) - terpesan;

  void tambahJumlah() {
    if (jumlah < stok) {
      setState(() {
        jumlah++;
      });
    }
  }

  void kurangiJumlah() {
    if (jumlah > 1) {
      setState(() {
        jumlah--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.produk;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Donat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!widget.admin)
            const Padding(
              padding: EdgeInsets.only(right: 14),
              child: TombolKeranjang(ukuran: 38),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GambarDonat(
              url: keTeks(product['image_url']),
              tinggi: MediaQuery.of(context).size.width - 36,
              radius: 24,
            ),

            const SizedBox(height: 18),

            Text(
              keTeks(product['name']),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: espresso,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              keTeks(product['category_name']),
              style: const TextStyle(fontSize: 14, color: camel),
            ),

            const SizedBox(height: 14),

            Text(
              rupiah(product['price']),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: cocoa,
              ),
            ),

            const SizedBox(height: 14),

            Text(
              keTeks(product['description']),
              style: const TextStyle(fontSize: 14, color: espresso),
            ),

            const SizedBox(height: 18),

            Text(
              stok > 0 ? 'Stok: $stok' : 'Stok habis',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: stok > 0 ? hijau : merah,
              ),
            ),

            // BAGIAN JUMLAH DAN PESAN HANYA UNTUK CUSTOMER
            if (!widget.admin) ...[
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Jumlah',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: espresso,
                    ),
                  ),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: jumlah > 1 ? kurangiJumlah : null,
                          icon: const Icon(Icons.remove),
                          color: cocoa,
                        ),

                        SizedBox(
                          width: 36,
                          child: Text(
                            '$jumlah',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: espresso,
                            ),
                          ),
                        ),

                        IconButton(
                          onPressed: stok > jumlah ? tambahJumlah : null,
                          icon: const Icon(Icons.add),
                          color: cocoa,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // [BARU] tambah ke keranjang
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: stok > 0
                      ? () {
                          final ditambah = keranjang.tambah(
                            Map<String, dynamic>.from(product)
                              ..['stock'] = stok,
                            jumlah,
                          );

                          if (ditambah > 0) {
                            tampilPesan(
                              context,
                              '${keTeks(product['name'])} masuk keranjang',
                            );
                          } else {
                            tampilPesan(
                              context,
                              'Jumlah di keranjang sudah mencapai stok',
                              berhasil: false,
                            );
                          }
                        }
                      : null,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text(
                    'Tambah ke Keranjang',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cocoa,
                    side: const BorderSide(color: cocoa, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: stok > 0
                      ? () async {
                          final berhasil = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CheckoutPage(produk: product, jumlah: jumlah),
                            ),
                          );

                          if (berhasil == true && mounted) {
                            setState(() {
                              terpesan += jumlah;
                              jumlah = 1;
                            });
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cocoa,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Beli Sekarang',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
