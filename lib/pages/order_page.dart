import 'package:flutter/material.dart';

import '../main.dart';
import '../server/api_service.dart';
import '../widget.dart';

class OrderListView extends StatefulWidget {
  final bool admin;

  // false = judul "Pesanan Saya" tidak ditulis lagi di dalam daftar
  // (dipakai saat judulnya sudah ada di bar atas)
  final bool tampilJudul;

  // kalau nilainya naik, daftar dimuat ulang (dipakai tombol refresh di bar atas)
  final ValueNotifier<int>? sinyalRefresh;

  const OrderListView({
    super.key,
    required this.admin,
    this.tampilJudul = true,
    this.sinyalRefresh,
  });

  @override
  State<OrderListView> createState() => _OrderListViewState();
}

class _OrderListViewState extends State<OrderListView> {
  List<dynamic> pesanan = [];
  bool loading = true;

  String filterAktif = 'Semua';

  @override
  void initState() {
    super.initState();
    widget.sinyalRefresh?.addListener(muatData);
    muatData();
  }

  @override
  void dispose() {
    widget.sinyalRefresh?.removeListener(muatData);
    super.dispose();
  }

  Future<void> muatData() async {
    if (!mounted) return;

    setState(() {
      loading = true;
    });

    try {
      final data = await ApiService.getOrders();

      if (!mounted) return;

      setState(() {
        pesanan = List<dynamic>.from(data);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      tampilPesan(context, 'Gagal mengambil pesanan', berhasil: false);
    }
  }

  Future<void> ubahStatus(int id, String status) async {
    try {
      final hasil = await ApiService.updateOrderStatus(id, status);

      if (!mounted) return;

      tampilPesan(
        context,
        hasil['message'] ?? 'Status berhasil diubah',
        berhasil: hasil['success'] == true,
      );

      if (hasil['success'] == true) {
        // [PERBAIKAN TANGGAL SELESAI] catat waktu saat admin menandai Selesai
        if (status.toLowerCase() == 'selesai') {
          await ApiService.simpanTanggalSelesai(id);
        }

        await muatData();
      }
    } catch (e) {
      if (!mounted) return;

      tampilPesan(context, 'Gagal mengubah status', berhasil: false);
    }
  }

  String? statusBerikutnya(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
      case 'pending':
        return 'Diproses';

      case 'diproses':
        return 'Selesai';

      default:
        return null;
    }
  }

  String teksTombol(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
      case 'pending':
        return 'Proses Pesanan';

      case 'diproses':
        return 'Tandai Selesai';

      default:
        return '';
    }
  }

  List<dynamic> get pesananTampil {
    if (filterAktif == 'Semua') {
      return pesanan;
    }

    return pesanan.where((p) {
      final status = namaStatus(keTeks(p['status']));

      return status.toLowerCase() == filterAktif.toLowerCase();
    }).toList();
  }

  String formatTanggal(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return '-';
    }

    try {
      final tanggal = DateTime.parse(value.toString()).toLocal();

      final bulan = [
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

      return '${tanggal.day} '
          '${bulan[tanggal.month - 1]} '
          '${tanggal.year}, '
          '${tanggal.hour.toString().padLeft(2, '0')}:'
          '${tanggal.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return value.toString();
    }
  }

  String namaPembayaran(Map<String, dynamic> p) {
    final metode = keTeks(p['payment_method']).trim().toUpperCase();

    if (metode == 'COD') {
      return 'COD';
    } else if (metode == 'TRANSFER') {
      return 'Transfer';
    } else {
      return 'Tidak tersedia';
    }
  }

  void bukaDetailPesanan(Map<String, dynamic> p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DetailPesananSheet(
          pesanan: p,
          admin: widget.admin,
          formatTanggal: formatTanggal,
          namaPembayaran: namaPembayaran,
          onUbahStatus: ubahStatus,
        );
      },
    );
  }

  Widget tombolStatus(Map<String, dynamic> p) {
    final status = keTeks(p['status']);

    final berikutnya = statusBerikutnya(status);

    if (berikutnya == null) {
      return const SizedBox();
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          ubahStatus(keInt(p['id']), berikutnya);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: berikutnya == 'Selesai' ? hijau : cocoa,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: Text(teksTombol(status)),
      ),
    );
  }

  Widget kartuPesanan(Map<String, dynamic> p) {
    final items = p['items'] is List ? p['items'] as List : [];

    int jumlahItem = 0;

    for (final item in items) {
      jumlahItem += keInt(item['quantity']);
    }

    String produkPertama = '';

    if (items.isNotEmpty) {
      produkPertama = keTeks(items.first['product_name']);
    }

    return GestureDetector(
      onTap: () {
        bukaDetailPesanan(p);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: khaki.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pesanan #${p['id']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: espresso,
                    ),
                  ),
                ),

                StatusChip(status: keTeks(p['status'])),
              ],
            ),

            const SizedBox(height: 6),

            Text(
              formatTanggal(p['created_at']),
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),

            // [BARU] tanggal & jam selesai (hanya kalau status Selesai)
            if (namaStatus(keTeks(p['status'])) == 'Selesai') ...[
              const SizedBox(height: 3),

              Text(
                'Selesai: ${formatTanggal(p['completed_at'])}',
                style: const TextStyle(
                  color: hijau,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],

            const SizedBox(height: 12),

            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: linen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.person_outline, color: cocoa),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.admin
                            ? 'Pemesan: ${keTeks(p['customer_name'])}'
                            : 'Penerima: ${keTeks(p['customer_name'])}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: espresso,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '$jumlahItem item pesanan',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 13),

            const Divider(color: khaki),

            const SizedBox(height: 8),

            if (produkPertama.isNotEmpty)
              Text(
                produkPertama +
                    (items.length > 1
                        ? ' + ${items.length - 1} produk lainnya'
                        : ''),
                style: const TextStyle(
                  color: cocoa,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total pesanan',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),

                Text(
                  rupiah(p['total_price']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: cocoa,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            const Row(
              children: [
                Icon(Icons.touch_app_outlined, size: 16, color: camel),
                SizedBox(width: 5),
                Text(
                  'Tekan untuk melihat detail pesanan',
                  style: TextStyle(fontSize: 11, color: camel),
                ),
              ],
            ),

            if (widget.admin) ...[const SizedBox(height: 12), tombolStatus(p)],
          ],
        ),
      ),
    );
  }

  Widget filterPesanan() {
    final daftarFilter = ['Semua', 'Menunggu', 'Diproses', 'Selesai'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
      child: Row(
        children: daftarFilter.map((filter) {
          final aktif = filterAktif == filter;

          return GestureDetector(
            onTap: () {
              setState(() {
                filterAktif = filter;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
              decoration: BoxDecoration(
                color: aktif ? cocoa : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: aktif ? cocoa : khaki),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  color: aktif ? Colors.white : cocoa,
                  fontSize: 12,
                  fontWeight: aktif ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget pesanKosong() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 150),

        const Icon(Icons.receipt_long_outlined, size: 55, color: camel),

        const SizedBox(height: 12),

        Center(
          child: Text(
            filterAktif == 'Semua'
                ? 'Belum ada pesanan'
                : 'Belum ada pesanan $filterAktif',
            style: const TextStyle(
              color: espresso,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        const SizedBox(height: 5),

        const Center(
          child: Text(
            'Pesanan akan muncul di sini',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: cocoa));
    }

    final data = pesananTampil;

    return Column(
      children: [
        if (widget.tampilJudul)
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    // admin melihat semua pesanan, customer hanya miliknya
                    widget.admin ? 'Kelola Pesanan' : 'Pesanan Saya',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: espresso,
                    ),
                  ),
                ),

                IconButton(
                  onPressed: muatData,
                  icon: const Icon(Icons.refresh_rounded, color: cocoa),
                ),
              ],
            ),
          ),

        filterPesanan(),

        Expanded(
          child: RefreshIndicator(
            color: cocoa,
            onRefresh: muatData,
            child: data.isEmpty
                ? pesanKosong()
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 30),
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      return kartuPesanan(data[index] as Map<String, dynamic>);
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class DetailPesananSheet extends StatelessWidget {
  final Map<String, dynamic> pesanan;
  final bool admin;

  final String Function(dynamic) formatTanggal;

  final String Function(Map<String, dynamic>) namaPembayaran;

  final Future<void> Function(int, String) onUbahStatus;

  const DetailPesananSheet({
    super.key,
    required this.pesanan,
    required this.admin,
    required this.formatTanggal,
    required this.namaPembayaran,
    required this.onUbahStatus,
  });

  Widget judulBagian(String judul) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        judul,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: espresso,
        ),
      ),
    );
  }

  Widget informasi(String label, String nilai, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: linen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: camel),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),

                const SizedBox(height: 3),

                Text(
                  nilai.isEmpty ? '-' : nilai,
                  style: const TextStyle(
                    color: espresso,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget itemProduk(Map<String, dynamic> item) {
    final nama = keTeks(item['product_name']);

    final jumlah = keInt(item['quantity']);

    final subtotal = keInt(item['subtotal']);

    int hargaSatuan = 0;

    if (jumlah > 0) {
      hargaSatuan = subtotal ~/ jumlah;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: khaki.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          // [PERBAIKAN] foto produk dari API
          SizedBox(
            width: 56,
            height: 56,
            child: GambarDonat(
              url: keTeks(item['image_url']),
              tinggi: 56,
              radius: 14,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: espresso,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${rupiah(hargaSatuan)} × $jumlah',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Text(
            rupiah(subtotal),
            style: const TextStyle(fontWeight: FontWeight.bold, color: cocoa),
          ),
        ],
      ),
    );
  }

  Widget totalPembayaran() {
    final total = keInt(pesanan['total_price']);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cocoa,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),

              Text(
                rupiah(total),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                color: Colors.white70,
                size: 17,
              ),

              const SizedBox(width: 6),

              Text(
                'Metode: ${namaPembayaran(pesanan)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget tombolAdmin(BuildContext context) {
    final status = keTeks(pesanan['status']);

    String? berikutnya;

    if (status.toLowerCase() == 'menunggu' ||
        status.toLowerCase() == 'pending') {
      berikutnya = 'Diproses';
    } else if (status.toLowerCase() == 'diproses') {
      berikutnya = 'Selesai';
    }

    if (berikutnya == null) {
      return const SizedBox();
    }

    final teks = berikutnya == 'Diproses' ? 'Proses Pesanan' : 'Tandai Selesai';

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () async {
            await onUbahStatus(keInt(pesanan['id']), berikutnya!);

            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: berikutnya == 'Selesai' ? hijau : cocoa,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            teks,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = pesanan['items'] is List ? pesanan['items'] as List : [];

    final nama = keTeks(pesanan['customer_name']);

    final phone = keTeks(pesanan['phone']);

    final alamat = keTeks(pesanan['address']);

    final catatan = keTeks(pesanan['note']);

    final status = keTeks(pesanan['status']);

    return DraggableScrollableSheet(
      initialChildSize: 0.90,
      minChildSize: 0.55,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: linen,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: khaki,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Detail Pesanan',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: espresso,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                'Pesanan #${pesanan['id']}',
                                style: const TextStyle(
                                  color: camel,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        StatusChip(status: status),
                      ],
                    ),

                    const SizedBox(height: 22),

                    judulBagian('Informasi Pesanan'),

                    informasi(
                      'Tanggal pesanan',
                      formatTanggal(pesanan['created_at']),
                      Icons.calendar_today_outlined,
                    ),

                    // [BARU] tanggal & jam selesai, tepat di bawah tanggal pesanan
                    if (namaStatus(keTeks(pesanan['status'])) == 'Selesai')
                      informasi(
                        'Tanggal selesai',
                        formatTanggal(pesanan['completed_at']),
                        Icons.event_available_outlined,
                      ),

                    informasi(
                      'Metode pembayaran',
                      namaPembayaran(pesanan),
                      Icons.payments_outlined,
                    ),

                    const SizedBox(height: 8),

                    judulBagian('Detail Produk'),

                    if (items.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'Detail produk tidak tersedia.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    else
                      ...items.map((item) {
                        return itemProduk(Map<String, dynamic>.from(item));
                      }),

                    const SizedBox(height: 8),

                    totalPembayaran(),

                    const SizedBox(height: 22),

                    judulBagian('Data Penerima'),

                    informasi('Nama penerima', nama, Icons.person_outline),

                    informasi('Nomor HP', phone, Icons.phone_outlined),

                    informasi('Alamat', alamat, Icons.location_on_outlined),

                    informasi(
                      'Catatan pesanan',
                      catatan.isEmpty ? 'Tidak ada catatan' : catatan,
                      Icons.edit_note_outlined,
                    ),

                    if (admin) tombolAdmin(context),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class OrdersPage extends StatelessWidget {
  final bool admin;

  const OrdersPage({super.key, required this.admin});

  @override
  Widget build(BuildContext context) {
    // customer: halaman sendiri dengan tombol kembali + refresh di bar atas
    if (!admin) {
      return const _HalamanPesananCustomer();
    }

    // admin: dipakai sebagai tab, judul "Kelola Pesanan" ada di dalam daftar
    return Scaffold(
      backgroundColor: linen,
      body: SafeArea(child: OrderListView(key: UniqueKey(), admin: true)),
    );
  }
}

// ←  Pesanan Saya                                   ⟳
class _HalamanPesananCustomer extends StatefulWidget {
  const _HalamanPesananCustomer();

  @override
  State<_HalamanPesananCustomer> createState() =>
      _HalamanPesananCustomerState();
}

class _HalamanPesananCustomerState extends State<_HalamanPesananCustomer> {
  final ValueNotifier<int> sinyalRefresh = ValueNotifier<int>(0);

  @override
  void dispose() {
    sinyalRefresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: linen,
      appBar: AppBar(
        title: const Text(
          'Pesanan Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => sinyalRefresh.value++,
            icon: const Icon(Icons.refresh_rounded, color: cocoa),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: OrderListView(
          admin: false,
          tampilJudul: false,
          sinyalRefresh: sinyalRefresh,
        ),
      ),
    );
  }
}
