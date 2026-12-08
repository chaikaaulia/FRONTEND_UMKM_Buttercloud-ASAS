import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Alamat backend (Dev Tunnel VS Code, port 5000 harus berstatus Public).
  // Kalau nanti backend sudah di-deploy permanen, ganti alamat ini.
  static String get baseUrl {
    return 'https://backend-umkm-buttercloud-asas.vercel.app/api';
  }

  // Header supaya request tidak dicegat halaman peringatan Microsoft
  // Dev Tunnels. Aman dibiarkan walau nanti sudah tidak pakai tunnel.
  static const Map<String, String> _tunnel = {
    'X-Tunnel-Skip-AntiPhishing-Page': 'true',
  };

  // Alamat server tanpa "/api" (dipakai untuk gambar)
  static String get serverUrl {
    return baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
  }

  // Memperbaiki alamat gambar dari API supaya bisa tampil:
  // - "/uploads/a.jpg"                  -> "<server>/uploads/a.jpg"
  // - "uploads/a.jpg"                   -> "<server>/uploads/a.jpg"
  // - "a.jpg" (nama file saja)          -> "<server>/uploads/a.jpg"
  // - "http://localhost:5000/..."       -> host disesuaikan dgn server
  // - "uploads\\a.jpg" (backslash)      -> diganti ke "/"
  static String fixImageUrl(dynamic raw) {
    var url = (raw ?? '').toString().trim();

    if (url.isEmpty || url == 'null') return '';

    url = url.replaceAll('\\', '/');

    if (url.startsWith('http://') || url.startsWith('https://')) {
      final uri = Uri.tryParse(url);

      if (uri != null && (uri.host == 'localhost' || uri.host == '127.0.0.1')) {
        final server = Uri.parse(serverUrl);

        return uri
            .replace(
              scheme: server.scheme,
              host: server.host,
              port: server.port,
            )
            .toString();
      }

      return url;
    }

    if (url.startsWith('//')) return 'https:$url';

    // buang awalan "public/" kalau ada
    url = url.replaceFirst(RegExp(r'^/?public/'), '');

    // kalau cuma nama file, anggap ada di folder uploads
    if (!url.contains('/')) {
      url = 'uploads/$url';
    }

    if (!url.startsWith('/')) url = '/$url';

    return Uri.encodeFull('$serverUrl$url');
  }

  // Decode response dengan aman (kalau server balas bukan JSON,
  // tidak langsung crash).
  static Map<String, dynamic> _decode(String body, int statusCode) {
    try {
      final hasil = jsonDecode(body);

      if (hasil is Map<String, dynamic>) return hasil;

      return {'success': false, 'message': 'Format respon server tidak valid'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Respon server tidak valid (kode $statusCode)',
      };
    }
  }

  static List<dynamic> _ambilData(String body) {
    try {
      final hasil = jsonDecode(body);

      if (hasil is Map && hasil['data'] is List) {
        return List<dynamic>.from(hasil['data']);
      }

      if (hasil is List) return hasil;
    } catch (e) {
      // abaikan, kembalikan list kosong
    }

    return [];
  }

  static Future<String?> _token() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString('token');
  }

  // login

  // ==========================================
  // CEK SESSION LOGIN
  // ==========================================
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final token = await _token();

    if (token == null || token.isEmpty) {
      return null;
    }

    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: {'Authorization': 'Bearer $token', ..._tunnel},
    );

    if (response.statusCode == 401 ||
        response.statusCode == 403 ||
        response.statusCode == 404) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('token');
      await prefs.remove('name');
      await prefs.remove('email');
      await prefs.remove('role');

      return null;
    }

    final hasil = _decode(response.body, response.statusCode);

    if (hasil['success'] == true) {
      return hasil['data']['user'];
    }

    return null;
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json', ..._tunnel},
      body: jsonEncode({'email': email, 'password': password}),
    );

    return _decode(response.body, response.statusCode);
  }

  // register
  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json', ..._tunnel},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    return _decode(response.body, response.statusCode);
  }

  // mengambil produk
  static Future<List<dynamic>> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: _tunnel,
    );

    return _ambilData(response.body);
  }

  // mengambil kategori
  static Future<List<dynamic>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: _tunnel,
    );

    return _ambilData(response.body);
  }

  // tambah / edit produk
  static Future<Map<String, dynamic>> saveProduct({
    int? id,
    required int categoryId,
    required String name,
    required String description,
    required String price,
    required String stock,
    XFile? image,
  }) async {
    final token = await _token();

    if (token == null || token.isEmpty) {
      return {'success': false, 'message': 'Token tidak ditemukan'};
    }

    final request = http.MultipartRequest(
      id == null ? 'POST' : 'PUT',
      Uri.parse(id == null ? '$baseUrl/products' : '$baseUrl/products/$id'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.headers.addAll(_tunnel);

    request.fields['id_category'] = categoryId.toString();
    request.fields['name'] = name;
    request.fields['description'] = description;
    request.fields['price'] = price;
    request.fields['stock'] = stock;

    if (image != null) {
      final bytes = await image.readAsBytes();

      String contentType = 'image/jpeg';

      final namaFile = image.name.toLowerCase();

      if (namaFile.endsWith('.png')) {
        contentType = 'image/png';
      } else if (namaFile.endsWith('.webp')) {
        contentType = 'image/webp';
      } else if (namaFile.endsWith('.jpg') || namaFile.endsWith('.jpeg')) {
        contentType = 'image/jpeg';
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: image.name,
          contentType: MediaType.parse(contentType),
        ),
      );
    }

    final response = await request.send();

    final body = await response.stream.bytesToString();

    return _decode(body, response.statusCode);
  }

  // hapus produk
  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    final token = await _token();

    if (token == null || token.isEmpty) {
      return {'success': false, 'message': 'Token tidak ditemukan'};
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: {'Authorization': 'Bearer $token', ..._tunnel},
    );

    return _decode(response.body, response.statusCode);
  }

  // customer membuat pesanan
  static Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> items,
    required String customerName,
    required String phone,
    required String address,
    String note = '',
    required String paymentMethod,
  }) async {
    final token = await _token();

    if (token == null || token.isEmpty) {
      return {'success': false, 'message': 'Token tidak ditemukan'};
    }

    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        ..._tunnel,
      },
      body: jsonEncode({
        'items': items,
        'customer_name': customerName,
        'phone': phone,
        'address': address,
        'note': note,
        'payment_method': paymentMethod,
        // nama lain, jaga-jaga kalau backend memakai nama field berbeda
        'paymentMethod': paymentMethod,
        'metode_pembayaran': paymentMethod,
      }),
    );

    return _decode(response.body, response.statusCode);
  }

  // customer / admin melihat pesanan
  static Future<List<dynamic>> getOrders() async {
    final token = await _token();

    if (token == null || token.isEmpty) {
      return [];
    }

    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: {'Authorization': 'Bearer $token', ..._tunnel},
    );

    final data = _ambilData(response.body);

    // [PERBAIKAN] samakan field metode pembayaran & tanggal selesai
    final prefs = await SharedPreferences.getInstance();

    for (final o in data) {
      if (o is Map) {
        _lengkapiPesanan(o, prefs);
      }
    }

    return data;
  }

  // ---------------------------------------------------------------
  // [PERBAIKAN] Metode pembayaran & tanggal selesai
  // ---------------------------------------------------------------

  static String _isi(Map o, List<String> kunci) {
    for (final k in kunci) {
      final v = o[k]?.toString().trim() ?? '';

      if (v.isNotEmpty && v != 'null') return v;
    }

    return '';
  }

  // Menyeragamkan data pesanan dari server:
  //  - o['payment_method']  : 'COD' / 'TRANSFER'
  //  - o['completed_at']    : waktu pesanan ditandai Selesai (kalau sudah)
  static void _lengkapiPesanan(Map o, SharedPreferences prefs) {
    final id = o['id']?.toString() ?? '';

    // ----- metode pembayaran -----
    // Pilihan customer yang tersimpan di HP ini dianggap paling benar,
    // kalau tidak ada baru pakai data dari server.
    var metode = prefs.getString('order_pay_$id') ?? '';

    if (metode.isEmpty) {
      metode = _isi(o, [
        'payment_method',
        'paymentMethod',
        'metode_pembayaran',
        'payment',
        'metode',
      ]);
    }

    final m = metode.toUpperCase();

    if (m.contains('TRANSFER') || m.contains('TF') || m.contains('BANK')) {
      o['payment_method'] = 'TRANSFER';
    } else if (m.contains('COD')) {
      o['payment_method'] = 'COD';
    } else {
      o['payment_method'] = metode;
    }

    // ----- tanggal selesai -----
    final status = o['status']?.toString().toLowerCase() ?? '';

    if (status == 'selesai') {
      var selesai = _isi(o, [
        'completed_at',
        'finished_at',
        'selesai_at',
        'tanggal_selesai',
        'done_at',
      ]);

      if (selesai.isEmpty) {
        selesai = prefs.getString('order_done_$id') ?? '';
      }

      if (selesai.isEmpty) {
        // terakhir: pakai waktu update terakhir dari server
        selesai = _isi(o, ['updated_at', 'updatedAt']);
      }

      o['completed_at'] = selesai;
    } else {
      o['completed_at'] = '';
    }
  }

  // dipanggil setelah pesanan berhasil dibuat
  static Future<void> simpanMetodePembayaran(dynamic id, String metode) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('order_pay_$id', metode);
  }

  // dipanggil setelah admin menandai pesanan Selesai
  static Future<void> simpanTanggalSelesai(int id) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('order_done_$id', DateTime.now().toIso8601String());
  }

  // admin mengubah status pesanan
  //
  // Backend menerima:
  // Menunggu
  // Diproses
  // Selesai
  static Future<Map<String, dynamic>> updateOrderStatus(
    int id,
    String status,
  ) async {
    final token = await _token();

    if (token == null || token.isEmpty) {
      return {'success': false, 'message': 'Token tidak ditemukan'};
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/orders/$id/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        ..._tunnel,
      },
      body: jsonEncode({'status': status}),
    );

    return _decode(response.body, response.statusCode);
  }
}
