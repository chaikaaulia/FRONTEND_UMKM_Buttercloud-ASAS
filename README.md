# 🍩 DonatKu — Frontend (Flutter)

Aplikasi pemesanan donat **DonatKu** untuk UMKM, dibuat dengan **Flutter**. Satu aplikasi melayani dua peran:

- **Customer** — lihat menu, cari & filter, keranjang, checkout (COD / Transfer), pantau pesanan.
- **Admin** — kelola produk (tambah/edit/hapus + foto), kelola status pesanan.

> Nama package: `hallowrod` • Judul aplikasi: **DonatKu**
> Backend pasangannya: **Project_Backend_AAS** (lihat `README_Backend.md`). Aplikasi **tidak bisa dipakai tanpa backend yang berjalan**.

---

## Daftar Isi

1. [Fitur](#1-fitur)
2. [Tech Stack & Package](#2-tech-stack--package)
3. [Struktur Folder](#3-struktur-folder)
4. [Prasyarat](#4-prasyarat)
5. [Instalasi & Menjalankan](#5-instalasi--menjalankan)
6. [Konfigurasi Alamat Backend](#6-konfigurasi-alamat-backend)
7. [Alur & Navigasi Aplikasi](#7-alur--navigasi-aplikasi)
8. [Penjelasan Halaman](#8-penjelasan-halaman)
9. [State, Penyimpanan Lokal & Helper](#9-state-penyimpanan-lokal--helper)
10. [Integrasi API (`ApiService`)](#10-integrasi-api-apiservice)
11. [Validasi Form](#11-validasi-form)
12. [Tema & Warna](#12-tema--warna)
13. [Build & Rilis](#13-build--rilis)
14. [Catatan Penting & Masalah yang Ditemukan](#14-catatan-penting--masalah-yang-ditemukan)

---

## 1. Fitur

### Customer
- Register & login (sesi tersimpan di HP, tidak perlu login ulang saat aplikasi dibuka kembali*).
- **Beranda** & **Menu**: daftar donat, pencarian nama/kategori, filter kategori.
- **Detail produk**: pilih jumlah (dibatasi stok), tambah ke keranjang, atau beli langsung.
- **Keranjang**: centang item, ubah jumlah, hapus, "pilih semua", total harga otomatis.
- **Checkout**: isi nama, no. HP, alamat, catatan; pilih **COD** atau **Transfer**.
- **Halaman sukses pesanan** setelah checkout.
- **Pesanan**: riwayat pesanan, filter status (Semua / Menunggu / Diproses / Selesai), detail pesanan, tanggal & jam selesai.
- **Profil** & logout.

### Admin
- **Kelola Produk**: daftar, cari, filter kategori, tambah, edit, hapus (dengan dialog konfirmasi), upload foto dari galeri.
- **Kelola Pesanan**: lihat semua pesanan, filter status, ubah status (`Menunggu → Diproses → Selesai`).
- **Profil** & logout.

> *Lihat [catatan #5](#14-catatan-penting--masalah-yang-ditemukan): aplikasi selalu mulai dari halaman Login (belum auto-login).

---

## 2. Tech Stack & Package

- **Flutter** (SDK Dart `^3.12.2`, lihat `pubspec.yaml`)
- Material 3 (`ColorScheme.fromSeed`), font `Roboto`
- State management: **`ChangeNotifier` + `ValueNotifier` + `setState`** (tanpa Provider/Bloc)

| Package | Versi | Fungsi |
|---|---|---|
| `http` | ^1.6.0 | Request ke REST API |
| `http_parser` | ^4.1.2 | `MediaType` untuk upload gambar multipart |
| `image_picker` | ^1.2.4 | Memilih foto produk dari galeri |
| `shared_preferences` | ^2.5.6 | Menyimpan token & data login |
| `cupertino_icons` | ^1.0.8 | Ikon |
| `flutter_lints` *(dev)* | ^6.0.0 | Aturan lint |

**Asset:** `assets/Buttercloud.png` (terdaftar di `pubspec.yaml`).
**Platform yang ada di project:** Android, iOS, Web, Windows, macOS, Linux.

---

## 3. Struktur Folder

```
Project_Frontend AAS/
├── pubspec.yaml
├── analysis_options.yaml
├── assets/
│   └── Buttercloud.png
├── android/ ios/ web/ windows/ macos/ linux/     # Folder platform bawaan Flutter
├── test/widget_test.dart
└── lib/
    ├── main.dart              # Entry point, tema & konstanta warna
    ├── widget.dart            # Widget & helper bersama
    ├── server/
    │   └── api_service.dart   # SEMUA komunikasi ke backend
    ├── home/                  # Konten tab untuk customer
    │   ├── home_beranda.dart  # Tab Beranda
    │   ├── home_menu.dart     # Tab Menu
    │   └── product_card.dart  # Kartu produk
    └── pages/
        ├── login_page.dart
        ├── register_page.dart
        ├── home_page.dart         # Shell customer (bottom nav 5 tab)
        ├── admin_page.dart        # Shell admin (bottom nav 3 tab) + Kelola Produk
        ├── detail_page.dart       # Detail produk
        ├── keranjang_page.dart    # Model & state keranjang (bukan halaman UI)
        ├── cart_page.dart         # UI keranjang
        ├── checkout_page.dart     # Checkout + OrderSuccessPage
        ├── order_page.dart        # Daftar & detail pesanan (customer & admin)
        ├── product_form_page.dart # Form tambah/edit produk (admin)
        ├── profile_page.dart      # Profil & logout
        └── category_button.dart   # Chip kategori
```

> `build/`, `.dart_tool/`, `.idea/`, dan `flutter_*.log` adalah file hasil generate/IDE — tidak perlu di-commit.

---

## 4. Prasyarat

- **Flutter SDK** terbaru yang membawa **Dart ≥ 3.12.2** (cek: `flutter --version`)
- Untuk Android: **Android Studio** + emulator/HP asli (USB debugging)
- Untuk Web: **Google Chrome**
- **Backend DonatKu sudah berjalan** (default di port `5000`)

Cek lingkungan:

```bash
flutter doctor
```

---

## 5. Instalasi & Menjalankan

```bash
# 1. Masuk ke folder frontend
cd "Project_Frontend AAS"

# 2. Ambil semua package
flutter pub get

# 3. Pastikan backend sudah jalan (lihat README_Backend.md)

# 4. Jalankan aplikasi
flutter run                    # pilih device yang tersedia
flutter run -d chrome          # di browser
flutter run -d windows         # di Windows desktop
flutter run -d emulator-5554   # di emulator Android tertentu
```

Perintah lain:

```bash
flutter devices        # lihat device yang terdeteksi
flutter analyze        # cek kode
flutter test           # jalankan test
flutter clean          # bersihkan cache build jika ada error aneh
```

---

## 6. Konfigurasi Alamat Backend

Alamat backend diatur di **`lib/server/api_service.dart`** (getter `baseUrl`):

| Target menjalankan | Alamat yang dipakai otomatis |
|---|---|
| Android Emulator | `http://10.0.2.2:5000/api` |
| Chrome / Windows / macOS / Linux / iOS Simulator | `http://localhost:5000/api` |
| **HP Android/iOS asli** | ❗ **harus diubah manual** |

### Memakai HP asli

1. Laptop dan HP harus di **Wi-Fi yang sama**.
2. Cari IP laptop (`ipconfig` di Windows / `ifconfig` di Mac/Linux), mis. `192.168.1.10`.
3. Ubah `baseUrl`:
   ```dart
   static String get baseUrl {
     return 'http://192.168.1.10:5000/api';
   }
   ```
4. Pastikan firewall mengizinkan port 5000.

### Memakai backend yang sudah di-deploy

Ganti dengan URL HTTPS server, mis. `https://api.domainmu.com/api`.

> `serverUrl` (alamat tanpa `/api`) diturunkan otomatis dari `baseUrl`. `fixImageUrl()` juga otomatis mengganti host `localhost` pada URL gambar sesuai platform, sehingga gambar tetap tampil di emulator.

---

## 7. Alur & Navigasi Aplikasi

```
                        ┌──────────────┐
         App start ───► │  LoginPage   │ ◄────────── Logout (hapus sesi)
                        └──────┬───────┘
              Register ◄───────┤
         (RegisterPage)        │ login sukses
                               ▼
              ┌────────────────┴─────────────────┐
         role = "customer"                  role = "admin"
              ▼                                   ▼
   ┌─────────────────────┐             ┌─────────────────────┐
   │ HomePage (5 tab)    │             │ AdminPage (3 tab)   │
   │ Beranda │ Menu      │             │ Produk │ Pesanan    │
   │ Keranjang │ Pesanan │             │ Profil              │
   │ Profil              │             └─────────────────────┘
   └─────────────────────┘
```

**Alur belanja customer:**

```
Beranda/Menu ─► DetailPage ─┬─► Tambah ke keranjang ─► CartPage ─► CheckoutPage ─► OrderSuccessPage
                            └─► Beli langsung ───────────────────► CheckoutPage ─► OrderSuccessPage
                                                                                        │
                                                                          Tab "Pesanan" ◄┘
```

Setelah login, aplikasi menyimpan `token`, `name`, `email`, `role` lalu mengarahkan sesuai role (`admin` → `AdminPage`, selain itu → `HomePage`).

---

## 8. Penjelasan Halaman

| File | Class | Peran |
|---|---|---|
| `main.dart` | `MyApp` | `MaterialApp`, tema, `home: LoginPage()` |
| `login_page.dart` | `LoginPage` | Form email+password → `ApiService.login`, simpan sesi, arahkan per role |
| `register_page.dart` | `RegisterPage` | Daftar akun customer baru |
| `home_page.dart` | `HomePage` | Shell customer: `IndexedStack` + bottom nav (Beranda, Menu, Keranjang, Pesanan, Profil); memuat produk, kategori, pencarian, jumlah per produk; mendengarkan `stokBerubah` untuk refresh stok |
| `home/home_beranda.dart` | `HomeBeranda` | Tab beranda: sapaan, pencarian, chip kategori, daftar produk |
| `home/home_menu.dart` | `HomeMenu` | Tab menu lengkap + pencarian & filter |
| `home/product_card.dart` | `ProductCard` | Kartu produk (gambar, harga, stok, tombol +/−, tambah ke keranjang), buka `DetailPage` |
| `pages/detail_page.dart` | `DetailPage` | Detail produk, pilih jumlah, **Tambah Keranjang** / **Beli Langsung** |
| `pages/keranjang_page.dart` | `ItemKeranjang`, `Keranjang` | Model & state keranjang (`ChangeNotifier`), instance global `keranjang` |
| `pages/cart_page.dart` | `CartPage`, `TombolKeranjang` | UI keranjang: centang, ubah qty, hapus, total, lanjut checkout; menyinkronkan stok terbaru dari server |
| `pages/checkout_page.dart` | `CheckoutPage`, `OrderSuccessPage` | Form penerima + metode bayar → `createOrder`; halaman sukses |
| `pages/order_page.dart` | `OrdersPage`, `OrderListView`, `DetailPesananSheet` | Daftar pesanan + filter status; admin dapat tombol **Proses Pesanan / Tandai Selesai**; bottom sheet detail |
| `pages/admin_page.dart` | `AdminPage`, `_KelolaProdukPage` | Shell admin (Produk, Pesanan, Profil) + manajemen produk |
| `pages/product_form_page.dart` | `ProductFormPage` | Form tambah/edit produk, pilih kategori (dari API), pilih foto (`image_picker`, kualitas 70, lebar maks 1200px) |
| `pages/profile_page.dart` | `ProfilePage` | Info akun, shortcut menu, **logout** (dialog konfirmasi) |
| `pages/category_button.dart` | `CategoryButton` | Chip filter kategori |
| `widget.dart` | `GambarDonat`, `TombolUtama`, `KolomInput`, `StatusChip` | Widget UI bersama + helper |

---

## 9. State, Penyimpanan Lokal & Helper

### State global (di file masing-masing)

| Nama | Tipe | Lokasi | Fungsi |
|---|---|---|---|
| `keranjang` | `Keranjang` (`ChangeNotifier`) | `keranjang_page.dart` | Isi keranjang, item tercentang, total; **hanya di memori** (hilang saat aplikasi ditutup) |
| `stokBerubah` | `ValueNotifier<int>` | `widget.dart` | Dinaikkan setelah pesanan sukses → halaman Beranda/Menu mengambil ulang stok |

Aturan keranjang: jumlah tidak boleh melebihi stok; barang baru otomatis tercentang; `perbaruiStok()` menyamakan keranjang dengan stok terbaru (item habis dihapus).

### `SharedPreferences` (penyimpanan lokal)

| Key | Isi | Dihapus saat logout? |
|---|---|---|
| `token` | JWT dari backend | Ya |
| `name` | Nama user | Ya |
| `email` | Email user | Ya |
| `role` | `admin` / `customer` | Ya |
| `order_pay_<id>` | Metode bayar yang dipilih customer untuk pesanan `<id>` | **Tidak** |
| `order_done_<id>` | Waktu pesanan ditandai selesai (cadangan) | **Tidak** |

### Helper di `widget.dart`

| Fungsi | Kegunaan |
|---|---|
| `keInt(value)` | Konversi aman dynamic → int (menerima `"8000.00"`, angka, null) |
| `keTeks(value)` | Konversi aman ke String |
| `ambilGambar(produk)` | Mencari URL gambar dari field `image_url` / `image` / `gambar` / `photo` |
| `rupiah(value)` | Format angka ke Rupiah |
| `tampilPesan(context, pesan, {berhasil})` | Snackbar sukses/gagal |
| `warnaStatus(status)` / `namaStatus(status)` | Warna & nama status (Menunggu/Diproses/Selesai; `pending` dianggap Menunggu) |

---

## 10. Integrasi API (`ApiService`)

Semua request ada di `lib/server/api_service.dart` (class statis). Respon di-decode dengan aman: jika server membalas non-JSON, aplikasi tidak crash.

| Method Dart | HTTP | Endpoint backend | Auth | Dipakai di |
|---|---|---|---|---|
| `login(email, password)` | POST | `/auth/login` | – | LoginPage |
| `register(name, email, password)` | POST | `/auth/register` | – | RegisterPage |
| `getProducts()` | GET | `/products` | – | Beranda, Menu, Admin, Cart |
| `getCategories()` | GET | `/categories` | – | ProductFormPage |
| `saveProduct(...)` | POST / PUT | `/products` atau `/products/:id` (multipart) | 🔐 Token | ProductFormPage |
| `deleteProduct(id)` | DELETE | `/products/:id` | 🔐 Token | Admin |
| `createOrder(...)` | POST | `/orders` | 🔐 Token | CheckoutPage |
| `getOrders()` | GET | `/orders` | 🔐 Token | OrderListView |
| `updateOrderStatus(id, status)` | PATCH | `/orders/:id/status` | 🔐 Token | OrderListView (admin) |

Token diambil dari `SharedPreferences` dan dikirim sebagai `Authorization: Bearer <token>`.

**Body `createOrder`:**
```json
{
  "items": [{ "product_id": 12, "quantity": 2 }],
  "customer_name": "Budi",
  "phone": "081234567890",
  "address": "Jl. Mawar No. 5",
  "note": "",
  "payment_method": "COD"
}
```
(Aplikasi juga mengirim `paymentMethod` & `metode_pembayaran` sebagai cadangan; backend hanya membaca `payment_method`.)

**Body `saveProduct`** (`multipart/form-data`): `id_category`, `name`, `description`, `price`, `stock`, dan file `image` (opsional saat edit). Tipe file dideteksi dari ekstensi (`.jpg/.jpeg/.png/.webp`).

**Penyeragaman data pesanan** (`_lengkapiPesanan`): setelah `getOrders()`, setiap pesanan dilengkapi field `payment_method` (`COD`/`TRANSFER`) dan `completed_at` — dengan urutan prioritas data lokal HP → data server → `updated_at`.

**Endpoint backend yang belum dipakai UI:** CRUD kategori (`POST/PUT/DELETE /categories`), `GET /products/:id`, dan `DELETE /orders/:id`. Kategori saat ini hanya bisa dikelola lewat API/Postman/database.

---

## 11. Validasi Form

| Form | Aturan |
|---|---|
| Register | Nama wajib; email harus mengandung `@`; password minimal 6 karakter |
| Login | Email & password wajib |
| Checkout | Nama wajib; **No. HP minimal 9 angka**; alamat wajib; catatan opsional |
| Produk (admin) | Nama wajib; harga & stok harus angka; kategori dipilih; foto wajib saat **tambah** (backend menolak tanpa gambar) |

Validasi server (stok, kategori, format file, dll.) tetap berlaku dan pesannya ditampilkan lewat snackbar.

---

## 12. Tema & Warna

Didefinisikan di `lib/main.dart` (palet cokelat hangat bertema donat):

| Konstanta | Hex | Pemakaian |
|---|---|---|
| `linen` | `#F5F1EA` | Background utama |
| `khaki` | `#D7C9B8` | Border input |
| `camel` | `#B2967D` | Ikon/teks tidak aktif |
| `cocoa` | `#7D5A44` | Warna utama (seed tema, tombol, ikon aktif) |
| `espresso` | `#4A342A` | Teks utama |
| `hijau` | `#4C7A57` | Sukses / status Selesai |
| `merah` | `#B94A48` | Error / hapus / logout |

Status pesanan: **Menunggu** = kuning-emas `#D59B32`, **Diproses** = `cocoa`, **Selesai** = `hijau`.

---

## 13. Build & Rilis

```bash
# Android APK
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk

# Android App Bundle (Play Store)
flutter build appbundle --release

# Web
flutter build web --release        # hasil: build/web

# Windows
flutter build windows --release
```

⚠️ **Sebelum build rilis Android**, baca catatan #1 dan #2 di bawah (izin internet & HTTP).

---

## 14. Catatan Penting & Masalah yang Ditemukan

1. 🔴 **Izin INTERNET belum ada di manifest rilis Android.** `android.permission.INTERNET` hanya ada di `android/app/src/debug/AndroidManifest.xml`. APK **release** tidak akan bisa mengakses backend. Tambahkan di `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
2. 🔴 **Backend berupa HTTP (bukan HTTPS).** Android 9+ memblokir lalu lintas HTTP biasa pada build rilis. Untuk produksi pakai backend HTTPS, atau (hanya untuk uji coba) tambahkan `android:usesCleartextTraffic="true"` pada tag `<application>`.
3. 🟠 **Alamat backend hardcode** di `ApiService.baseUrl`. Untuk HP asli/produksi harus diedit manual. Sebaiknya dipindah ke `--dart-define`, mis. `String.fromEnvironment('API_URL')`.
4. 🟠 **Bug berpotensi di kategori backend** (`PUT/DELETE /categories/:id` memakai kolom `id`, bukan `id_category`) — lihat README Backend. UI belum memakai endpoint ini, tapi akan muncul jika fitur kelola kategori ditambahkan.
5. 🟡 **Belum ada auto-login.** `main.dart` selalu membuka `LoginPage`; token tersimpan tapi tidak dipakai untuk melewati login saat aplikasi dibuka ulang. Token backend juga kedaluwarsa dalam 1 hari, dan respons `401` belum ditangani khusus (otomatis logout).
6. 🟡 **Metode bayar & tanggal selesai disimpan di HP** (`order_pay_*`, `order_done_*`) sebagai cadangan. Data ini hanya ada di perangkat tersebut — di perangkat lain, nilai diambil dari server (`payment_method` & `completed_at`), jadi pastikan backend yang jadi sumber utama.
7. 🟡 **Keranjang hanya di memori** — hilang saat aplikasi ditutup.
8. 🟡 **Tidak ada instruksi pembayaran Transfer** (nomor rekening/QRIS) di halaman checkout; hanya teks "Pembayaran dilakukan melalui transfer." dan tidak ada unggah bukti bayar.
9. 🟡 **Admin belum bisa menghapus pesanan** dan **belum ada kelola kategori** di UI, walau endpoint backend tersedia.
10. 🟡 **Waktu:** backend mengirim UTC; frontend mengubah ke waktu lokal saat ditampilkan. Tanggal di `OrderSuccessPage` memakai jam perangkat (`DateTime.now()`).
11. ℹ️ `test/widget_test.dart` masih bawaan template Flutter dan kemungkinan gagal karena `MyApp` tidak lagi berupa counter app — perbarui atau hapus.
12. ℹ️ Folder `build/`, `.dart_tool/` (termasuk data profil Chrome), `.idea/`, `local.properties`, dan log ikut ter-zip. Bersihkan dengan `flutter clean` sebelum membagikan/commit; `local.properties` berisi path SDK lokal.
13. ℹ️ Nama class/file campuran Indonesia–Inggris (`keranjang_page.dart` = model, `cart_page.dart` = UI). Disarankan dirapikan agar tidak membingungkan anggota tim baru.