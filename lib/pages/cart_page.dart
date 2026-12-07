import 'package:flutter/material.dart';

import './keranjang_page.dart';
import '../main.dart';
import '../server/api_service.dart';
import '../widget.dart';
import 'checkout_page.dart';

// Ikon keranjang dengan angka jumlah barang (dipasang di beranda, menu, detail)
class TombolKeranjang extends StatelessWidget {
  final double ukuran;

  const TombolKeranjang({super.key, this.ukuran = 46});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: keranjang,
      builder: (context, _) {
        final jumlah = keranjang.totalBarang;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            );
          },
          child: Badge(
            isLabelVisible: jumlah > 0,
            label: Text('$jumlah'),
            backgroundColor: merah,
            child: CircleAvatar(
              radius: ukuran / 2,
              backgroundColor: khaki,
              child: Icon(
                Icons.shopping_bag_outlined,
                color: cocoa,
                size: ukuran * 0.48,
              ),
            ),
          ),
        );
      },
    );
  }
}

class CartPage extends StatefulWidget {
  // true = dipakai sebagai tab di navigasi bawah (tanpa tombol kembali)
  final bool sebagaiTab;

  // dipanggil tombol "Lihat Menu" saat keranjang kosong (khusus tab)
  final VoidCallback? onLihatMenu;

  const CartPage({super.key, this.sebagaiTab = false, this.onLihatMenu});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  void initState() {
    super.initState();
    segarkanStok();
  }

  // ambil stok terbaru supaya jumlah di keranjang tidak melebihi stok
  Future<void> segarkanStok() async {
    if (keranjang.kosong) return;

    try {
      final data = await ApiService.getProducts();

      final berubah = keranjang.perbaruiStok(data);

      if (!mounted) return;

      if (berubah) {
        tampilPesan(
          context,
          'Keranjang disesuaikan dengan stok terbaru',
          berhasil: false,
        );
      }
    } catch (e) {
      // abaikan, pakai data yang ada
    }
  }

  Future<void> konfirmasiKosongkan() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kosongkan keranjang'),
        content: const Text('Semua donat di keranjang akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Kosongkan', style: TextStyle(color: merah)),
          ),
        ],
      ),
    );

    if (ya == true) {
      keranjang.kosongkan();
    }
  }

  void checkout() {
    final items = keranjang.daftarTerpilih.map((e) {
      return <String, dynamic>{'produk': e.produk, 'jumlah': e.jumlah};
    }).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutPage(items: items, dariKeranjang: true),
      ),
    );
  }

  Widget tombolJumlah(ItemKeranjang item) {
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: cocoa,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: item.jumlah > 1
                ? () => keranjang.ubahJumlah(item.id, item.jumlah - 1)
                : null,
            child: SizedBox(
              width: 30,
              height: 32,
              child: Icon(
                Icons.remove,
                size: 18,
                color: item.jumlah > 1 ? Colors.white : camel,
              ),
            ),
          ),

          SizedBox(
            width: 28,
            child: Center(
              child: Text(
                '${item.jumlah}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),

          GestureDetector(
            onTap: item.jumlah < item.stok
                ? () => keranjang.ubahJumlah(item.id, item.jumlah + 1)
                : null,
            child: SizedBox(
              width: 30,
              height: 32,
              child: Icon(
                Icons.add,
                size: 18,
                color: item.jumlah < item.stok ? Colors.white : camel,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget ikonCentang(bool aktif) {
    return Icon(
      aktif ? Icons.check_circle : Icons.circle_outlined,
      size: 26,
      color: aktif ? hijau : camel,
    );
  }

  Widget kartuItem(ItemKeranjang item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // [BARU] centang pilih barang
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => keranjang.pilih(item.id, !keranjang.dipilih(item.id)),
            child: Padding(
              padding: const EdgeInsets.only(right: 10, top: 28, bottom: 28),
              child: ikonCentang(keranjang.dipilih(item.id)),
            ),
          ),

          SizedBox(
            width: 84,
            height: 84,
            child: GambarDonat(
              url: keTeks(item.produk['image_url']),
              tinggi: 84,
              radius: 14,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        keTeks(item.produk['name']),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: espresso,
                        ),
                      ),
                    ),

                    GestureDetector(
                      onTap: () => keranjang.hapus(item.id),
                      child: const Icon(
                        Icons.delete_outline,
                        size: 21,
                        color: merah,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 3),

                Text(
                  rupiah(item.harga),
                  style: const TextStyle(fontSize: 12, color: camel),
                ),

                const SizedBox(height: 3),

                Text(
                  item.jumlah >= item.stok
                      ? 'Stok maksimal tercapai'
                      : 'Stok ${item.stok}',
                  style: TextStyle(
                    fontSize: 11,
                    color: item.jumlah >= item.stok ? merah : hijau,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    tombolJumlah(item),

                    Text(
                      rupiah(item.subtotal),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: cocoa,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget keranjangKosong() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.shopping_bag_outlined, size: 60, color: camel),

          const SizedBox(height: 12),

          const Text(
            'Keranjang masih kosong',
            style: TextStyle(
              color: espresso,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Yuk pilih donat favoritmu dulu.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: 190,
            child: TombolUtama(
              teks: 'Lihat Menu',
              onTekan: widget.onLihatMenu ?? () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget barBawah() {
    final adaTerpilih = keranjang.totalBarangTerpilih > 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // pilih semua
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => keranjang.pilihSemua(!keranjang.semuaDipilih),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ikonCentang(keranjang.semuaDipilih),

                  const SizedBox(height: 2),

                  const Text(
                    'Semua',
                    style: TextStyle(fontSize: 11, color: cocoa),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    rupiah(keranjang.hargaTerpilih),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: cocoa,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            SizedBox(
              width: 150,
              child: TombolUtama(
                teks: 'Checkout (${keranjang.totalBarangTerpilih})',
                onTekan: adaTerpilih ? checkout : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: keranjang,
      builder: (context, _) {
        final items = keranjang.daftar;

        return Scaffold(
          backgroundColor: linen,
          appBar: AppBar(
            automaticallyImplyLeading: !widget.sebagaiTab,
            title: const Text(
              'Keranjang',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              if (items.isNotEmpty)
                TextButton(
                  onPressed: konfirmasiKosongkan,
                  child: const Text(
                    'Kosongkan',
                    style: TextStyle(color: merah),
                  ),
                ),
            ],
          ),
          body: items.isEmpty
              ? keranjangKosong()
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                        children: items.map(kartuItem).toList(),
                      ),
                    ),

                    barBawah(),
                  ],
                ),
        );
      },
    );
  }
}
