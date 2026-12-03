import 'package:flutter/material.dart';

import 'data.dart';
import 'komponen.dart';
import 'riwayat_page.dart';
import 'kasir_page.dart';

class HelpAction extends StatelessWidget {
  const HelpAction({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Help Center',
      onPressed: () {
        if (ModalRoute.of(context)?.settings.name == '/help') {
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            settings: RouteSettings(name: '/help'),
            builder: (context) => HelpPage(),
          ),
        );
      },
      icon: Icon(Icons.help_outline_rounded, color: roseDark, size: 26),
    );
  }
}

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  String search = '';
  String category = 'Semua';
  final searchController = TextEditingController();

  // Panduan sesuai fitur yang sudah tersedia di Cherinette.
  final Map<String, Map<String, String>> questions = {
    'Akun & Login': {
      'Bagaimana cara masuk atau membuat akun?':
          '1. Buka Akun dari navigasi aplikasi.\n2. Pilih login dengan Google.\n3. Pilih akun Google yang ingin digunakan.\n4. Akun anggota akan dibuat otomatis saat login pertama berhasil.',
      'Apakah bisa memesan tanpa login?':
          'Bisa. Gunakan aplikasi sebagai Guest, pilih menu dan lakukan checkout seperti biasa. Guest tidak memperoleh poin dan tidak dapat menukar voucher poin.',
      'Bagaimana cara mengubah profil?':
          'Buka Akun, lalu ubah nama tampilan, nomor telepon atau tanggal lahir pada bagian profil. Email mengikuti akun Google yang digunakan.',
    },
    'Menu & Keranjang': {
      'Bagaimana cara mencari makanan atau minuman?':
          '1. Buka Menu.\n2. Gunakan kolom Search untuk mencari nama makanan atau minuman.\n3. Gunakan filter kategori dan negara untuk mempersempit pilihan.\n4. Ketuk kartu menu untuk melihat detail produk.',
      'Bagaimana cara menambahkan produk ke Cart?':
          '1. Pilih produk dari Home atau Menu.\n2. Tentukan topping, jumlah dan catatan jika diperlukan.\n3. Tambahkan produk ke Cart.\n4. Buka Cart untuk memeriksa produk dan jumlahnya sebelum checkout.',
      'Apa perbedaan Edit dan Customize another?':
          'Ketuk jumlah atau Edit pada kartu Menu. Edit mengubah satu baris pesanan yang dipilih. Customize another membuat pilihan baru; topping atau catatan yang berbeda tetap tersimpan sebagai baris terpisah.',
      'Bagaimana cara menyimpan produk favorit?':
          'Ketuk ikon hati pada produk untuk menambah atau menghapus favorit. Daftar favorit dapat dilihat melalui Akun dan tersimpan terpisah untuk setiap akun.',
    },
    'Pesanan & Pembayaran': {
      'Bagaimana cara checkout pesanan?':
          '1. Buka Cart dan periksa pesanan.\n2. Lanjutkan ke Checkout.\n3. Pilih Dine In atau Delivery.\n4. Isi nomor meja atau alamat pengantaran.\n5. Pilih metode pembayaran dan periksa total harga.\n6. Tekan Place Order, lalu ikuti petunjuk pada halaman pembayaran sampai nomor pesanan muncul.',
      'Apa perbedaan Dine In dan Delivery?':
          'Dine In digunakan untuk makan di restoran dan membutuhkan nomor meja 1–999. Delivery membutuhkan alamat pengantaran. Biaya delivery sebesar 5% dari subtotal dengan minimum Rp2.000, sebelum promo gratis ongkir.',
      'Bagaimana cara membayar pesanan?':
          'Pilih QRIS atau Pay at Cashier (COD untuk Delivery). Ikuti petunjuk pembayaran yang ditampilkan. Jika QRIS belum tersedia, ikuti arahan untuk membayar di kasir. Setelah pesanan tersimpan, tunjukkan nomor pesanan dan bukti pembayaran kepada kasir. Tombol pelanggan tidak memverifikasi transfer secara otomatis.',
      'Bagaimana cara melihat status atau membatalkan pesanan?':
          'Buka Akun lalu Riwayat Pesanan. Status Menunggu pembayaran berarti pembayaran belum dikonfirmasi, Diproses berarti sudah dikonfirmasi, dan Selesai berarti pesanan selesai. Pesanan yang belum dibayar dapat dibatalkan melalui riwayat; pesanan yang sudah dibayar tidak dapat dibatalkan melalui tombol pelanggan.',
    },
    'Promo & Voucher': {
      'Bagaimana cara claim atau membatalkan voucher promo?':
          '1. Buka Home dan geser banner promo.\n2. Tekan Claim Voucher pada promo yang diinginkan.\n3. Tombol berubah menjadi Voucher Active. Promo diterapkan otomatis jika syarat terpenuhi.\n4. Tekan kembali Voucher Active untuk membatalkan promo.\n5. Periksa potongan dan total harga saat checkout.',
      'Apa saja promo yang tersedia?':
          'SWEET10: diskon 10% subtotal makanan.\nFREEDELIV: gratis 100% biaya pengantaran untuk Delivery.\nUNTAR5K: potongan Rp5.000 dengan minimum subtotal Rp40.000.\nHanya satu promo atau voucher poin yang dapat digunakan dalam satu pesanan.',
      'Bagaimana cara mendapatkan poin?':
          'Login sebagai anggota dan lakukan pemesanan. Setiap kelipatan Rp10.000 belanja makanan setelah diskon mendapat 1 poin, tanpa menghitung ongkir. Contoh: Rp100.000 mendapat 10 poin. Poin masuk setelah kasir mengonfirmasi pembayaran, satu kali per pesanan.',
      'Bagaimana cara menukar dan menggunakan voucher poin?':
          'Buka Akun dan tukarkan 1.000 poin menjadi voucher Rp20.000. Pilih voucher pada Checkout. Potongan maksimal sebesar subtotal makanan, tidak dapat digabung promo lain, dan berlaku satu pesanan. Jika pesanan dibatalkan sebelum dibayar, voucher kembali tersedia.',
    },
    'Pengaturan & Data': {
      'Bagaimana cara mengubah tema dan ukuran tulisan?':
          'Buka Akun, lalu atur Dark Mode atau ukuran font sesuai kebutuhan. Pengaturan tersimpan pada perangkat, termasuk saat menggunakan aplikasi sebagai Guest.',
      'Di mana data akun dan pesanan disimpan?':
          'Profil, keranjang, favorit, pesanan, poin, voucher, dan pengaturan disimpan pada database SQLite di perangkat atau browser yang digunakan. Login Google hanya mengautentikasi akun; data belum tersinkronisasi antarperangkat. Foto menu tersimpan sebagai aset lokal.',
    },
    'Kendala & Solusi': {
      'Login Google gagal atau tidak muncul':
          '1. Pastikan koneksi internet aktif.\n2. Coba kembali dari halaman Akun dan pilih akun Google.\n3. Jika menggunakan browser, izinkan pop-up login jika diblokir.\n4. Jika masih gagal, gunakan mode Guest sementara dan laporkan pesan error kepada pengelola aplikasi.',
      'Checkout gagal atau tidak bisa Place Order':
          'Periksa apakah Cart berisi produk, nomor meja Dine In valid (1–999) atau alamat Delivery sudah diisi, serta metode pembayaran sudah dipilih. Baca pesan kesalahan yang tampil, perbaiki input, lalu coba lagi.',
      'Voucher aktif tetapi diskon tidak muncul':
          'Pastikan Cart tidak kosong, kode promo masih aktif dan syaratnya terpenuhi. FREEDELIV hanya memotong ongkir pada Delivery. UNTAR5K membutuhkan subtotal minimal Rp40.000. Voucher poin dan promo tidak dapat digunakan bersamaan. Periksa Order Summary sebelum menyimpan pesanan.',
      'Pembayaran sudah dilakukan tetapi status belum berubah':
          'Status tidak berubah otomatis setelah pelanggan membayar. Tunjukkan nomor pesanan dan bukti pembayaran kepada kasir agar pembayaran dikonfirmasi. Jangan membuat pesanan atau pembayaran baru hanya karena status belum berubah.',
      'Poin atau voucher tidak muncul':
          'Pastikan masuk ke akun Google yang benar dan menggunakan perangkat/browser yang sama. Poin hanya diberikan setelah kasir mengonfirmasi pembayaran. Periksa saldo dan riwayat pesanan. Jika masih berbeda, tunjukkan nomor pesanan kepada kasir.',
      'Data tidak muncul pada HP atau browser lain':
          'Gunakan perangkat dan browser yang sebelumnya dipakai untuk memesan. Database saat ini bersifat lokal dan login Google tidak menyinkronkan data. Jangan hapus data aplikasi atau penyimpanan browser jika masih membutuhkan riwayat pesanan.',
      'Aplikasi lambat, berhenti atau peta tidak tampil':
          'Periksa internet terutama untuk login dan peta online. Tutup dan buka kembali aplikasi jika tidak merespons. Periksa riwayat sebelum mengulangi pesanan agar tidak terjadi duplikasi. Foto menu merupakan aset lokal sehingga seharusnya tetap tampil tanpa internet.',
      'Muncul pesan error saat menyimpan data':
          'Catat pesan error, pastikan perangkat memiliki ruang penyimpanan, lalu buka kembali aplikasi dan periksa apakah perubahan sudah tersimpan. Jangan hapus database sebagai langkah pertama. Jika kendala berulang, sampaikan screenshot dan langkah yang dilakukan kepada pengelola aplikasi.',
    },
    'Panduan Kasir': {
      'Bagaimana cara membuka mode kasir?':
          'Buka Help Center dan pilih Mode kasir restoran pada bagian bawah. Masukkan PIN kasir yang diberikan oleh pengelola. Mode ini hanya untuk petugas restoran.',
      'Bagaimana cara mengonfirmasi pembayaran dan menyelesaikan pesanan?':
          '1. Buka Mode kasir restoran.\n2. Cocokkan nomor pesanan, total dan bukti pembayaran.\n3. Tekan Konfirmasi Pembayaran jika pembayaran sudah diterima. Status menjadi Diproses.\n4. Tekan Pesanan Selesai setelah pesanan diselesaikan. Daftar pesanan berasal dari database lokal perangkat.',
    },
  };

  final Map<String, IconData> categoryIcons = {
    'Akun & Login': Icons.person_outline,
    'Menu & Keranjang': Icons.shopping_cart_outlined,
    'Pesanan & Pembayaran': Icons.receipt_long_outlined,
    'Promo & Voucher': Icons.local_offer_outlined,
    'Pengaturan & Data': Icons.settings_outlined,
    'Kendala & Solusi': Icons.build_outlined,
    'Panduan Kasir': Icons.point_of_sale,
  };

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Widget categoryButton(String title, IconData icon) {
    final selected = category == title;
    return ChoiceChip(
      avatar: Icon(icon, color: roseDark, size: 18),
      label: Text(title),
      labelStyle: TextStyle(color: textDark),
      selected: selected,
      selectedColor: pinkPastel,
      backgroundColor: surfaceColor,
      side: BorderSide(color: selected ? roseMain : pinkPastel),
      onSelected: (value) {
        setState(() {
          category = value ? title : 'Semua';
        });
      },
    );
  }

  Widget questionCard(String title, String answer) {
    return Card(
      key: ValueKey(title),
      color: surfaceColor,
      margin: EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: pinkPastel),
      ),
      child: ExpansionTile(
        title: Text(title, style: TextStyle(color: textDark, fontWeight: FontWeight.w600)),
        iconColor: roseMain,
        collapsedIconColor: roseDark,
        shape: Border(),
        childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Text(answer, style: TextStyle(color: textDark, height: 1.6)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    final keyword = search.trim().toLowerCase();
    final results = <String, Map<String, String>>{};
    for (final group in questions.entries) {
      if (category != 'Semua' && category != group.key) {
        continue;
      }
      final matches = <String, String>{};
      for (final question in group.value.entries) {
        if (keyword.isEmpty ||
            '${group.key} ${question.key} ${question.value}'.toLowerCase().contains(keyword)) {
          matches[question.key] = question.value;
        }
      }
      if (matches.isNotEmpty) {
        results[group.key] = matches;
      }
    }

    return Scaffold(
      backgroundColor: pinkBackground,
      appBar: subAppBar(context, showHelp: false),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 850),
          child: ListView(
            padding: EdgeInsets.all(20),
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(color: pinkSoft, borderRadius: BorderRadius.circular(22)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionTitle('Help Center', 'Halo! Apa yang bisa kami bantu?'),
                    SizedBox(height: 8),
                    Text('Cari panduan penggunaan aplikasi Cherinette atau solusi untuk kendala yang kamu alami.', style: TextStyle(color: textDark, height: 1.5)),
                    SizedBox(height: 16),
                    TextField(
                      controller: searchController,
                      onChanged: (value) => setState(() {
                        search = value;
                        category = 'Semua';
                      }),
                      style: TextStyle(color: textDark),
                      decoration: InputDecoration(
                        hintText: 'Cari bantuan, misalnya voucher...',
                        prefixIcon: Icon(Icons.search, color: roseMain),
                        suffixIcon: search.isEmpty ? null : IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: Icon(Icons.close, color: roseDark),
                          onPressed: () {
                            searchController.clear();
                            setState(() => search = '');
                          },
                        ),
                        filled: true,
                        fillColor: surfaceColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: pinkPastel)),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              Text('Kategori Bantuan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textDark)),
              SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  categoryButton('Semua', Icons.apps),
                  for (final item in categoryIcons.entries) categoryButton(item.key, item.value),
                ],
              ),
              SizedBox(height: 24),
              if (results.isEmpty)
                Text('Tidak ada hasil. Coba kata kunci lain atau pilih kategori Semua.', style: TextStyle(color: textDark)),
              for (final group in results.entries) ...[
                Padding(
                  padding: EdgeInsets.only(bottom: 10, top: 8),
                  child: Row(
                    children: [
                      Icon(categoryIcons[group.key], color: roseMain),
                      SizedBox(width: 8),
                      Expanded(child: Text(group.key, style: TextStyle(color: textDark, fontSize: 17, fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
                for (final question in group.value.entries) questionCard(question.key, question.value),
                SizedBox(height: 14),
              ],
              Divider(color: pinkPastel),
              SizedBox(height: 12),
              sectionTitle('Masih membutuhkan bantuan?', 'Siapkan nomor pesanan (jika ada), screenshot error dan kronologi kendala. Sampaikan kepada kasir atau pengelola aplikasi Cherinette.'),
              SizedBox(height: 16),
              pinkButton(
                text: 'Riwayat Pesanan',
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => RiwayatPage()));
                },
              ),
              SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => KasirPage()));
                },
                icon: Icon(Icons.point_of_sale, color: roseMain),
                label: Text('Mode kasir restoran'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
