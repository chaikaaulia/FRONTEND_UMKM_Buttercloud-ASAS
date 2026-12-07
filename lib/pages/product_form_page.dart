import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../main.dart';
import '../server/api_service.dart';
import '../widget.dart';

class ProductFormPage extends StatefulWidget {
  final Map<String, dynamic>? produk;

  const ProductFormPage({super.key, this.produk});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final formKey = GlobalKey<FormState>();
  final nama = TextEditingController();
  final harga = TextEditingController();
  final stok = TextEditingController();
  final deskripsi = TextEditingController();

  List<dynamic> kategori = [];
  int? kategoriDipilih;
  XFile? gambar;
  Uint8List? gambarBytes;
  bool loading = false;

  bool get modeEdit => widget.produk != null;

  @override
  void initState() {
    super.initState();

    if (modeEdit) {
      final p = widget.produk!;

      nama.text = keTeks(p['name']);
      harga.text = keInt(p['price']).toString();
      stok.text = keInt(p['stock']).toString();
      deskripsi.text = keTeks(p['description']);

      final idKategori = keInt(p['id_category']);
      kategoriDipilih = idKategori > 0 ? idKategori : null;
    }

    muatKategori();
  }

  @override
  void dispose() {
    nama.dispose();
    harga.dispose();
    stok.dispose();
    deskripsi.dispose();
    super.dispose();
  }

  Future<void> muatKategori() async {
    try {
      kategori = await ApiService.getCategories();

      // Kalau API produk tidak mengirim id_category,
      // cari kategori berdasarkan nama kategorinya.
      if (kategoriDipilih == null && modeEdit) {
        final namaKategori = keTeks(
          widget.produk!['category_name'],
        ).trim().toLowerCase();

        for (final k in kategori) {
          if (keTeks(k['name']).trim().toLowerCase() == namaKategori) {
            kategoriDipilih = keInt(k['id_category']);
            break;
          }
        }
      }

      if (kategoriDipilih == null && kategori.isNotEmpty) {
        kategoriDipilih = keInt(kategori[0]['id_category']);
      }
    } catch (e) {
      if (mounted) {
        tampilPesan(context, 'Gagal mengambil kategori', berhasil: false);
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> pilihGambar() async {
    final hasil = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1200,
    );

    if (hasil == null) return;

    final bytes = await hasil.readAsBytes();

    if (!mounted) return;

    setState(() {
      gambar = hasil;
      gambarBytes = bytes;
    });
  }

  Future<void> simpan() async {
    if (!formKey.currentState!.validate()) return;

    if (kategoriDipilih == null) {
      tampilPesan(context, 'Pilih kategori dulu', berhasil: false);
      return;
    }

    if (!modeEdit && gambar == null) {
      tampilPesan(context, 'Pilih gambar produk', berhasil: false);
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final hasil = await ApiService.saveProduct(
        id: modeEdit ? keInt(widget.produk!['id']) : null,
        categoryId: kategoriDipilih!,
        name: nama.text.trim(),
        description: deskripsi.text.trim(),
        price: harga.text.trim(),
        stock: stok.text.trim(),
        image: gambar,
      );

      if (!mounted) return;

      tampilPesan(
        context,
        hasil['message']?.toString() ?? 'Selesai',
        berhasil: hasil['success'] == true,
      );

      if (hasil['success'] == true) {
        // true = halaman admin akan memuat ulang daftar produk
        Navigator.pop(context, true);
      } else {
        setState(() {
          loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      tampilPesan(context, 'Gagal menyimpan produk: $e', berhasil: false);

      setState(() {
        loading = false;
      });
    }
  }

  Widget pilihanGambar() {
    return InkWell(
      onTap: pilihGambar,
      borderRadius: BorderRadius.circular(22),
      child: gambarBytes != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.memory(
                gambarBytes!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            )
          : modeEdit
          ? GambarDonat(
              url: ambilGambar(widget.produk!),
              tinggi: 200,
              radius: 22,
            )
          : Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: khaki,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate, size: 40),
                  Text('Pilih gambar donat'),
                ],
              ),
            ),
    );
  }

  Widget pilihanKategori() {
    return DropdownButtonFormField<int>(
      isExpanded: true,
      initialValue:
          kategori.any((k) => keInt(k['id_category']) == kategoriDipilih)
          ? kategoriDipilih
          : null,
      decoration: const InputDecoration(
        labelText: 'Kategori',
        prefixIcon: Icon(Icons.category, color: camel),
      ),
      items: kategori.map((k) {
        return DropdownMenuItem<int>(
          value: keInt(k['id_category']),
          child: Text(keTeks(k['name']), overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          kategoriDipilih = value;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(modeEdit ? 'Edit Produk' : 'Tambah Produk')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              pilihanGambar(),

              TextButton(
                onPressed: pilihGambar,
                child: const Text('Ganti gambar'),
              ),

              KolomInput(
                controller: nama,
                label: 'Nama donat',
                ikon: Icons.bakery_dining,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Nama wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 14),

              pilihanKategori(),

              const SizedBox(height: 14),

              KolomInput(
                controller: harga,
                label: 'Harga',
                ikon: Icons.payments,
                jenisKeyboard: TextInputType.number,
                validator: (v) {
                  if (v == null || int.tryParse(v.trim()) == null) {
                    return 'Masukkan harga berupa angka';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 14),

              KolomInput(
                controller: stok,
                label: 'Stok',
                ikon: Icons.inventory,
                jenisKeyboard: TextInputType.number,
                validator: (v) {
                  if (v == null || int.tryParse(v.trim()) == null) {
                    return 'Masukkan stok berupa angka';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 14),

              KolomInput(
                controller: deskripsi,
                label: 'Deskripsi',
                ikon: Icons.notes,
                baris: 3,
              ),

              const SizedBox(height: 24),

              TombolUtama(
                teks: modeEdit ? 'Simpan Perubahan' : 'Tambah Produk',
                loading: loading,
                onTekan: simpan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
