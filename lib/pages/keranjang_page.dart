import 'package:flutter/foundation.dart';

import '../widget.dart';

// Satu baris barang di keranjang
class ItemKeranjang {
  Map<String, dynamic> produk;
  int jumlah;

  ItemKeranjang(this.produk, this.jumlah);

  int get id => keInt(produk['id']);

  int get stok => keInt(produk['stock']);

  int get harga => keInt(produk['price']);

  int get subtotal => harga * jumlah;
}

// Keranjang belanja (disimpan selama aplikasi terbuka)
class Keranjang extends ChangeNotifier {
  final Map<int, ItemKeranjang> _item = {};

  // id produk yang dicentang untuk dipesan
  final Set<int> _terpilih = {};

  List<ItemKeranjang> get daftar => _item.values.toList();

  bool get kosong => _item.isEmpty;

  // total semua donat (mis. 2 Milo + 3 Red Velvet = 5)
  int get totalBarang {
    var total = 0;

    for (final e in _item.values) {
      total += e.jumlah;
    }

    return total;
  }

  // ---- yang dicentang ----
  bool dipilih(int id) => _terpilih.contains(id);

  List<ItemKeranjang> get daftarTerpilih {
    return _item.values.where((e) => _terpilih.contains(e.id)).toList();
  }

  bool get semuaDipilih => _item.isNotEmpty && _terpilih.length == _item.length;

  int get totalBarangTerpilih {
    var total = 0;

    for (final e in daftarTerpilih) {
      total += e.jumlah;
    }

    return total;
  }

  int get hargaTerpilih {
    var total = 0;

    for (final e in daftarTerpilih) {
      total += e.subtotal;
    }

    return total;
  }

  void pilih(int id, bool nilai) {
    if (!_item.containsKey(id)) return;

    if (nilai) {
      _terpilih.add(id);
    } else {
      _terpilih.remove(id);
    }

    notifyListeners();
  }

  void pilihSemua(bool nilai) {
    _terpilih.clear();

    if (nilai) _terpilih.addAll(_item.keys);

    notifyListeners();
  }

  int get totalHarga {
    var total = 0;

    for (final e in _item.values) {
      total += e.subtotal;
    }

    return total;
  }

  // Menambah produk ke keranjang. Jumlah dibatasi stok.
  // Mengembalikan jumlah yang benar-benar ditambahkan (0 = stok sudah penuh).
  int tambah(Map<String, dynamic> produk, int jumlah) {
    final id = keInt(produk['id']);
    final stok = keInt(produk['stock']);

    final ada = _item[id];
    final sekarang = ada?.jumlah ?? 0;

    var baru = sekarang + jumlah;

    if (baru > stok) baru = stok;

    final tambahan = baru - sekarang;

    if (tambahan <= 0) return 0;

    if (ada == null) {
      _item[id] = ItemKeranjang(Map<String, dynamic>.from(produk), baru);

      // barang baru otomatis tercentang
      _terpilih.add(id);
    } else {
      ada.produk = Map<String, dynamic>.from(produk);
      ada.jumlah = baru;
    }

    notifyListeners();

    return tambahan;
  }

  void ubahJumlah(int id, int jumlah) {
    final ada = _item[id];

    if (ada == null) return;

    if (jumlah < 1) jumlah = 1;
    if (jumlah > ada.stok) jumlah = ada.stok;

    ada.jumlah = jumlah;

    notifyListeners();
  }

  void hapus(int id) {
    if (_item.remove(id) != null) {
      _terpilih.remove(id);

      notifyListeners();
    }
  }

  void kosongkan() {
    if (_item.isEmpty) return;

    _item.clear();
    _terpilih.clear();

    notifyListeners();
  }

  // Menyamakan keranjang dengan stok terbaru dari server.
  // Mengembalikan true kalau ada yang disesuaikan / dihapus.
  bool perbaruiStok(List<dynamic> produkTerbaru) {
    var berubah = false;

    for (final id in _item.keys.toList()) {
      final item = _item[id]!;

      Map<String, dynamic>? baru;

      for (final p in produkTerbaru) {
        if (p is Map && keInt(p['id']) == id) {
          baru = Map<String, dynamic>.from(p);
          break;
        }
      }

      if (baru == null || keInt(baru['stock']) <= 0) {
        _item.remove(id);
        _terpilih.remove(id);
        berubah = true;
        continue;
      }

      item.produk = baru;

      if (item.jumlah > item.stok) {
        item.jumlah = item.stok;
        berubah = true;
      }
    }

    notifyListeners();

    return berubah;
  }
}

final Keranjang keranjang = Keranjang();

// Memasukkan banyak pilihan sekaligus (dari tombol bawah beranda/menu).
// Mengembalikan jumlah donat yang masuk.
int tambahBanyak(List<dynamic> products, Map<int, int> pilihan) {
  var total = 0;

  pilihan.forEach((id, jumlah) {
    for (final p in products) {
      if (p is Map && keInt(p['id']) == id) {
        total += keranjang.tambah(Map<String, dynamic>.from(p), jumlah);
        break;
      }
    }
  });

  return total;
}
