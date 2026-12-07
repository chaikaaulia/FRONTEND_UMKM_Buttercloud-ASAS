import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import './keranjang_page.dart';
import '../main.dart';
import '../server/api_service.dart';
import '../widget.dart';
import 'order_page.dart';

class CheckoutPage extends StatefulWidget {
  // Beli langsung 1 produk (dari halaman detail)
  final Map<String, dynamic>? produk;
  final int jumlah;

  // Beli banyak produk sekaligus (dari keranjang)
  final List<Map<String, dynamic>>? items;
  final bool dariKeranjang;

  const CheckoutPage({
    super.key,
    this.produk,
    this.jumlah = 1,
    this.items,
    this.dariKeranjang = false,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final formKey = GlobalKey<FormState>();

  final nama = TextEditingController();
  final noHp = TextEditingController();
  final alamat = TextEditingController();
  final catatan = TextEditingController();

  bool loading = false;

  // Metode pembayaran
  String metodePembayaran = 'COD';

  @override
  void initState() {
    super.initState();
    isiNama();
  }

  Future<void> isiNama() async {
    final prefs = await SharedPreferences.getInstance();
    nama.text = prefs.getString('name') ?? '';
  }

  @override
  void dispose() {
    nama.dispose();
    noHp.dispose();
    alamat.dispose();
    catatan.dispose();
    super.dispose();
  }

  // daftar barang yang dibeli: [{produk: {...}, jumlah: n}, ...]
  List<Map<String, dynamic>> get daftar {
    if (widget.items != null) return widget.items!;

    return [
      {'produk': widget.produk, 'jumlah': widget.jumlah},
    ];
  }

  // jumlah semua donat yang dipesan
  int get jumlahBarang {
    var hasil = 0;

    for (final item in daftar) {
      hasil += keInt(item['jumlah']);
    }

    return hasil;
  }

  int get total {
    var hasil = 0;

    for (final item in daftar) {
      final produk = item['produk'] as Map;

      hasil += keInt(produk['price']) * keInt(item['jumlah']);
    }

    return hasil;
  }

  Future<void> buatPesanan() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final hasil = await ApiService.createOrder(
        items: daftar.map((item) {
          final produk = item['produk'] as Map;

          return <String, dynamic>{
            'product_id': produk['id'],
            'quantity': keInt(item['jumlah']),
          };
        }).toList(),
        customerName: nama.text.trim(),
        phone: noHp.text.trim(),
        address: alamat.text.trim(),
        note: catatan.text.trim(),
        paymentMethod: metodePembayaran,
      );

      if (!mounted) return;

      if (hasil['success'] == true) {
        final id = hasil['data']['id'];
        final totalPesanan = hasil['data']['total_price'];

        // [PERBAIKAN KONSISTEN] pakai metode yang benar-benar tersimpan
        // di server (kalau server tidak mengirim, pakai pilihan customer)
        final metodeServer = keTeks(hasil['data']['payment_method']).isNotEmpty
            ? keTeks(hasil['data']['payment_method'])
            : metodePembayaran;

        // [PERBAIKAN KONSISTEN] simpan rincian & total checkout SEBELUM
        // keranjang dikosongkan, supaya halaman berhasil bisa
        // menampilkan item yang sama dan membandingkan totalnya
        final totalCheckout = total;
        final rincian = daftar.map((item) {
          final produk = item['produk'] as Map;
          final jumlah = keInt(item['jumlah']);

          return <String, dynamic>{
            'nama': keTeks(produk['name']),
            'jumlah': jumlah,
            'harga': keInt(produk['price']),
          };
        }).toList();

        // simpan metode yang dipilih customer
        await ApiService.simpanMetodePembayaran(id, metodeServer);

        // pesanan dari keranjang -> hapus hanya barang yang dipesan
        if (widget.dariKeranjang) {
          for (final item in daftar) {
            keranjang.hapus(keInt((item['produk'] as Map)['id']));
          }
        }

        // [PERBAIKAN STOK] kabari halaman lain supaya stok diambil ulang
        stokBerubah.value++;

        if (!mounted) return;

        // [PERBAIKAN STOK] result: true -> halaman sebelumnya tahu
        // pesanan berhasil (sebelumnya otomatis null, jadi stok
        // tidak pernah di-refresh)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OrderSuccessPage(
              idPesanan: id,
              total: totalPesanan,
              metode: metodeServer,
              jumlahItem: jumlahBarang,
              totalCheckout: totalCheckout,
              rincian: rincian,
            ),
          ),
          result: true,
        );
      } else {
        tampilPesan(
          context,
          hasil['message'] ?? 'Gagal membuat pesanan',
          berhasil: false,
        );

        setState(() {
          loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      tampilPesan(context, 'Gagal terhubung ke server', berhasil: false);

      setState(() {
        loading = false;
      });
    }
  }

  Widget kartuProduk(Map<String, dynamic> produk, int jumlah) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // GAMBAR PRODUK
          SizedBox(
            width: 85,
            height: 85,
            child: GambarDonat(
              url: keTeks(produk['image_url']),
              tinggi: 85,
              radius: 15,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  keTeks(produk['name']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: espresso,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${rupiah(produk['price'])} × $jumlah',
                  style: const TextStyle(color: camel),
                ),

                const SizedBox(height: 5),

                Text(
                  rupiah(keInt(produk['price']) * jumlah),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: cocoa,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget pilihanPembayaran({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final dipilih = metodePembayaran == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          metodePembayaran = value;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: dipilih ? cocoa : khaki,
            width: dipilih ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: dipilih ? cocoa : camel, size: 28),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: espresso,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),

            Icon(
              dipilih ? Icons.radio_button_checked : Icons.radio_button_off,
              color: dipilih ? cocoa : camel,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pesanan kamu',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: espresso,
              ),
            ),

            const SizedBox(height: 12),

            // Informasi produk (bisa lebih dari satu)
            ...daftar.map((item) {
              return kartuProduk(
                item['produk'] as Map<String, dynamic>,
                keInt(item['jumlah']),
              );
            }),

            const SizedBox(height: 25),

            const Text(
              'Data Pemesan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: espresso,
              ),
            ),

            const SizedBox(height: 12),

            // Form pemesan
            Form(
              key: formKey,
              child: Column(
                children: [
                  KolomInput(
                    controller: nama,
                    label: 'Nama penerima',
                    ikon: Icons.person_outline,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Nama wajib diisi';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  KolomInput(
                    controller: noHp,
                    label: 'No. HP',
                    ikon: Icons.phone_outlined,
                    jenisKeyboard: TextInputType.phone,
                    validator: (v) {
                      if (v == null || v.trim().length < 9) {
                        return 'No. HP minimal 9 angka';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  KolomInput(
                    controller: alamat,
                    label: 'Alamat / lokasi pengambilan',
                    ikon: Icons.location_on_outlined,
                    baris: 3,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Alamat wajib diisi';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  KolomInput(
                    controller: catatan,
                    label: 'Catatan pesanan (opsional)',
                    ikon: Icons.edit_note_outlined,
                    baris: 3,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Metode Pembayaran',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: espresso,
              ),
            ),

            const SizedBox(height: 12),

            pilihanPembayaran(
              value: 'COD',
              title: 'COD',
              subtitle: 'Bayar saat pesanan diterima',
              icon: Icons.payments_outlined,
            ),

            pilihanPembayaran(
              value: 'TRANSFER',
              title: 'Transfer',
              subtitle: 'Bayar melalui transfer',
              icon: Icons.account_balance_outlined,
            ),

            const SizedBox(height: 10),

            // Total pesanan
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: khaki.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total Pesanan',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: espresso,
                      ),
                    ),
                  ),

                  Text(
                    rupiah(total),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: cocoa,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            TombolUtama(
              teks: 'Buat Pesanan',
              loading: loading,
              onTekan: buatPesanan,
            ),
          ],
        ),
      ),
    );
  }
}

// Halaman pesanan berhasil
class OrderSuccessPage extends StatelessWidget {
  final dynamic idPesanan;
  final dynamic total;
  final String metode;
  final int jumlahItem;

  // total yang tampil di halaman checkout (untuk dibandingkan dengan server)
  final int totalCheckout;

  // [{nama, jumlah, harga}, ...] item yang dipesan
  final List<Map<String, dynamic>> rincian;

  const OrderSuccessPage({
    super.key,
    required this.idPesanan,
    required this.total,
    this.metode = 'COD',
    this.jumlahItem = 0,
    this.totalCheckout = 0,
    this.rincian = const [],
  });

  // true kalau total dari server beda dengan total di checkout
  bool get totalBeda => totalCheckout > 0 && keInt(total) != totalCheckout;

  String get waktuSekarang {
    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final t = DateTime.now();

    return '${t.day} ${bulan[t.month - 1]} ${t.year}, '
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }

  String get namaMetode =>
      metode.toUpperCase() == 'TRANSFER' ? 'Transfer' : 'COD';

  String get petunjuk {
    if (metode.toUpperCase() == 'TRANSFER') {
      return 'Pembayaran dilakukan melalui transfer.';
    }

    return 'Siapkan pembayaran saat pesanan diterima.';
  }

  Widget baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),

          const SizedBox(width: 16),

          Flexible(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: espresso,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: linen,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: hijau.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      size: 70,
                      color: hijau,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Pesanan Berhasil!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: espresso,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Pesanan kamu sudah berhasil dibuat.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cocoa),
                  ),

                  const SizedBox(height: 24),

                  // RINGKASAN PESANAN
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: khaki.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Pesanan #${idPesanan.toString().padLeft(3, '0')}',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: espresso,
                                ),
                              ),
                            ),

                            const StatusChip(status: 'Menunggu'),
                          ],
                        ),

                        const SizedBox(height: 10),

                        const Divider(color: khaki, height: 1),

                        const SizedBox(height: 8),

                        // rincian item supaya total mudah dicek
                        ...rincian.map((r) {
                          final jumlah = keInt(r['jumlah']);
                          final harga = keInt(r['harga']);

                          return baris(
                            '${r['nama']} × $jumlah',
                            rupiah(harga * jumlah),
                          );
                        }),

                        if (rincian.isNotEmpty)
                          const Divider(color: khaki, height: 16),

                        baris('Tanggal pesanan', waktuSekarang),

                        if (jumlahItem > 0)
                          baris('Jumlah donat', '$jumlahItem item'),

                        baris('Metode pembayaran', namaMetode),

                        const SizedBox(height: 8),

                        const Divider(color: khaki, height: 1),

                        const SizedBox(height: 12),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total pembayaran',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: espresso,
                              ),
                            ),

                            Text(
                              rupiah(total),
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: cocoa,
                              ),
                            ),
                          ],
                        ),

                        // peringatan kalau total server beda dengan checkout
                        if (totalBeda) ...[
                          const SizedBox(height: 10),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Total di checkout ${rupiah(totalCheckout)}, '
                              'total dari server ${rupiah(total)}. '
                              'Harga produk mungkin berubah, cek Pesanan Saya.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 14),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: linen,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                size: 17,
                                color: camel,
                              ),

                              const SizedBox(width: 8),

                              Expanded(
                                child: Text(
                                  petunjuk,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: cocoa,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Lihat pesanan
                  TombolUtama(
                    teks: 'Lihat Pesanan Saya',
                    onTekan: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OrdersPage(admin: false),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 10),

                  // Kembali ke beranda
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () {
                        // kembali ke beranda (halaman paling awal)
                        Navigator.of(
                          context,
                        ).popUntil((route) => route.isFirst);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cocoa,
                        side: const BorderSide(color: khaki, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Kembali ke Beranda',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
