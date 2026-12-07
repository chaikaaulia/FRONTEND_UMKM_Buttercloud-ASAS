import 'package:flutter/material.dart';
import 'main.dart';
import 'server/api_service.dart';

// [PERBAIKAN STOK]
// Notifikasi global: dinaikkan setiap kali ada pesanan berhasil dibuat,
// supaya halaman yang menampilkan stok (beranda/menu) langsung ambil
// stok terbaru dari server.
final ValueNotifier<int> stokBerubah = ValueNotifier<int>(0);

int keInt(dynamic value) {
  if (value == null) return 0;

  if (value is int) return value;
  if (value is num) return value.round();

  final teks = value.toString().trim();

  if (teks.isEmpty) return 0;

  final angka = double.tryParse(teks);

  if (angka != null) return angka.round();

  return 0;
}

String keTeks(dynamic value) {
  return value?.toString() ?? '';
}

// Mengambil alamat gambar dari data produk
// (cek beberapa kemungkinan nama field dari API)
String ambilGambar(Map<dynamic, dynamic> produk) {
  for (final kunci in ['image_url', 'image', 'gambar', 'photo']) {
    final nilai = produk[kunci]?.toString().trim() ?? '';

    if (nilai.isNotEmpty && nilai != 'null') {
      return nilai;
    }
  }

  return '';
}

String rupiah(dynamic value) {
  final angka = keInt(value);
  final teks = angka.toString();
  final hasil = StringBuffer();

  for (var i = 0; i < teks.length; i++) {
    if (i > 0 && (teks.length - i) % 3 == 0) {
      hasil.write('.');
    }

    hasil.write(teks[i]);
  }

  return 'Rp$hasil';
}

void tampilPesan(BuildContext context, String pesan, {bool berhasil = true}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(pesan),
      backgroundColor: berhasil ? Colors.green : Colors.red,
    ),
  );
}

Color warnaStatus(String status) {
  switch (status.toLowerCase()) {
    case 'menunggu':
    case 'pending':
      return const Color(0xFFD59B32);
    case 'diproses':
      return cocoa;
    case 'selesai':
      return hijau;
    default:
      return Colors.grey;
  }
}

String namaStatus(String status) {
  switch (status.toLowerCase()) {
    case 'menunggu':
    case 'pending':
      return 'Menunggu';
    case 'diproses':
      return 'Diproses';
    case 'selesai':
      return 'Selesai';
    default:
      return status;
  }
}

// Widget untuk menampilkan gambar produk
class GambarDonat extends StatelessWidget {
  final String? url;
  final double? tinggi;
  final double radius;
  final BoxFit fit;

  const GambarDonat({
    super.key,
    this.url,
    this.tinggi,
    this.radius = 16,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final alamat = ApiService.fixImageUrl(url);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: double.infinity,
        height: tinggi,
        child: alamat.isNotEmpty
            ? Image.network(
                alamat,
                width: double.infinity,
                height: tinggi,
                fit: fit,
                // di Chrome/web: kalau gambar kena blokir CORS,
                // otomatis pakai <img> HTML supaya tetap tampil
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) {
                    return child;
                  }

                  return Container(
                    color: khaki,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(color: cocoa),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return ikonGambar();
                },
              )
            : ikonGambar(),
      ),
    );
  }

  Widget ikonGambar() {
    return Container(
      color: khaki,
      alignment: Alignment.center,
      child: const Icon(Icons.bakery_dining, color: camel, size: 44),
    );
  }
}

// Tombol utama
class TombolUtama extends StatelessWidget {
  final String teks;
  final VoidCallback? onTekan;
  final bool loading;

  const TombolUtama({
    super.key,
    required this.teks,
    required this.onTekan,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onTekan,
        style: ElevatedButton.styleFrom(
          backgroundColor: cocoa,
          foregroundColor: Colors.white,
          disabledBackgroundColor: camel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: loading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(teks, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

// Kolom input
class KolomInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData ikon;
  final bool sembunyikan;
  final TextInputType? jenisKeyboard;
  final int baris;
  final String? Function(String?)? validator;

  const KolomInput({
    super.key,
    required this.controller,
    required this.label,
    required this.ikon,
    this.sembunyikan = false,
    this.jenisKeyboard,
    this.baris = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: sembunyikan,
      keyboardType: jenisKeyboard,
      maxLines: baris,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: cocoa),
        prefixIcon: Icon(ikon, color: camel),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: khaki),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: khaki),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: cocoa),
        ),
      ),
    );
  }
}

// Status pesanan
class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final warna = warnaStatus(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        namaStatus(status),
        style: TextStyle(
          color: warna,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
