import 'package:flutter/material.dart';

import 'data.dart';
import 'komponen.dart';
import 'google_login.dart';
import 'riwayat_page.dart';
import 'detail_menu_page.dart';
import 'foto_menu.dart';
import 'login_page.dart';
import 'help_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool busy = false;
  String message = '';

  Future<void> login() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  Future<void> logout() async {
    if (busy) {
      return;
    }
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Keluar dari akun Google ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Logout'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) {
      return;
    }
    setState(() {
      busy = true;
      message = '';
    });
    try {
      await logoutGoogle();
      if (!mounted) {
        return;
      }
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
        (route) => false,
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          message = '$error';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  Future<void> edit() async {
    final name = TextEditingController(text: userName);
    final phone = TextEditingController(
      text: app.member?['phone'] as String? ?? '',
    );
    String birthday = app.member?['birthday'] as String? ?? '';
    String errorText = '';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, redraw) => AlertDialog(
          backgroundColor: surfaceColor,
          title: Text('Edit Profile', style: TextStyle(color: textDark)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: InputDecoration(labelText: 'Nama'),
                ),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: 'Nomor telepon'),
                ),
                SizedBox(height: 12),
                Text(
                  'Email Google: ${app.member?['email']}',
                  style: TextStyle(color: textSoft),
                ),
                TextButton.icon(
                  icon: Icon(Icons.calendar_month),
                  label: Text(
                    birthday.isEmpty ? 'Pilih tanggal lahir' : birthday,
                  ),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: dialogContext,
                      initialDate:
                          DateTime.tryParse(birthday) ?? DateTime(2000),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (date != null && dialogContext.mounted) {
                      redraw(() {
                        birthday = date.toIso8601String().split('T').first;
                      });
                    }
                  },
                ),
                if (errorText.isNotEmpty)
                  Text(errorText, style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                try {
                  await app.editProfile(name.text, phone.text, birthday);
                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                } catch (error) {
                  if (dialogContext.mounted) {
                    redraw(() {
                      errorText = '$error';
                    });
                  }
                }
              },
              child: Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    // Dialog animasinya selesai sebelum controller dilepas.
    await Future<void>.delayed(Duration(milliseconds: 250));
    name.dispose();
    phone.dispose();
  }

  Future<void> redeem() async {
    if (busy) {
      return;
    }
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Tukar Poin'),
        content: Text('Tukar 1.000 poin menjadi satu voucher diskon Rp20.000?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Tukar'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) {
      return;
    }
    setState(() {
      busy = true;
      message = '';
    });
    try {
      await app.redeem();
      if (mounted) {
        setState(() {
          message = 'Voucher Rp20.000 sudah masuk ke akunmu.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          message = error.toString().replaceFirst('Bad state: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  Widget headerCard() {
    final photo = app.member?['photo'] as String? ?? '';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            pinkPastel,
            app.darkMode ? Color(0xFF583746) : Color(0xFFF48FB1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: shadowPink, blurRadius: 22, offset: Offset(0, 10)),
        ],
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: surfaceColor,
            child: photo.isEmpty
                ? Icon(Icons.person, color: roseMain, size: 48)
                : ClipOval(
                    child: Image.network(
                      photo,
                      width: 84,
                      height: 84,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.person, color: roseMain, size: 48),
                    ),
                  ),
          ),
          SizedBox(height: 12),
          Text(
            userName,
            style: TextStyle(
              fontSize: 24,
              color: roseDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (app.member != null)
            Text('${app.member!['email']}', style: TextStyle(color: textSoft)),
          SizedBox(height: 8),
          Text(memberLevel(), style: TextStyle(color: roseDark)),
          SizedBox(height: 14),
          if (app.uid.isEmpty) ...[
            Text(
              'Login untuk mengumpulkan poin dan menukar voucher.',
              textAlign: TextAlign.center,
              style: TextStyle(color: textDark),
            ),
            SizedBox(height: 12),
            pinkButton(
              text: busy ? 'Menghubungkan...' : 'Login dengan Google',
              icon: Icons.login,
              onPressed: login,
            ),
            TextButton(
              onPressed: login,
              child: Text(
                'Sign up dengan Google',
                style: TextStyle(color: roseDark),
              ),
            ),
          ] else ...[
            Wrap(
              spacing: 12,
              children: [
                TextButton.icon(
                  onPressed: edit,
                  icon: Icon(Icons.edit),
                  label: Text('Edit Profile'),
                ),
                TextButton.icon(
                  onPressed: logout,
                  icon: Icon(Icons.logout),
                  label: Text('Logout'),
                ),
              ],
            ),
            if (lastGoogleSync != null)
              Text(
                'Profil diperbarui dari Google',
                style: TextStyle(fontSize: 12, color: textSoft),
              ),
          ],
        ],
      ),
    );
  }

  Widget pointCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cherry Points',
            style: TextStyle(
              color: textDark,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            '${formatRupiah(loyaltyPoints).replaceFirst('Rp ', '')} poin',
            style: TextStyle(
              color: roseMain,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Rp10.000 = 1 poin setelah pembayaran dikonfirmasi.\n1.000 poin = voucher Rp20.000.',
            style: TextStyle(color: textSoft, height: 1.5),
          ),
          SizedBox(height: 12),
          LinearProgressIndicator(
            value: (loyaltyPoints / 1000).clamp(0.0, 1.0),
            color: roseMain,
            backgroundColor: pinkSoft,
          ),
          SizedBox(height: 14),
          pinkButton(
            text: busy ? 'Memproses...' : 'Tukar 1.000 Poin',
            onPressed: redeem,
          ),
          SizedBox(height: 16),
          Text(
            'Voucher Saya',
            style: TextStyle(color: textDark, fontWeight: FontWeight.bold),
          ),
          if (app.vouchers.isEmpty)
            Text('Belum ada voucher.', style: TextStyle(color: textSoft)),
          for (final voucher in app.vouchers)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.local_offer_outlined, color: roseMain),
              title: Text('Diskon Rp20.000', style: TextStyle(color: textDark)),
              subtitle: Text(
                voucher['usedBy'] == null
                    ? 'Tersedia • satu kali pakai'
                    : 'Sudah digunakan',
                style: TextStyle(color: textSoft),
              ),
              trailing: voucher['usedBy'] == null
                  ? TextButton(
                      onPressed: () async {
                        try {
                          await app.chooseVoucher(voucher['id'] as String);
                          if (mounted) {
                            goToTab(context, 2);
                          }
                        } catch (error) {
                          if (mounted) {
                            setState(() {
                              message = '$error';
                            });
                          }
                        }
                      },
                      child: Text('Pakai'),
                    )
                  : null,
            ),
        ],
      ),
    );
  }

  Widget settingsCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pengaturan',
            style: TextStyle(
              color: textDark,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Dark mode', style: TextStyle(color: textDark)),
            value: app.darkMode,
            activeThumbColor: roseMain,
            onChanged: (value) {
              saveQuietly(app.settings(dark: value));
            },
          ),
          DropdownButtonFormField<double>(
            initialValue: app.fontScale,
            decoration: InputDecoration(labelText: 'Ukuran font'),
            items: [
              DropdownMenuItem(value: 0.9, child: Text('Kecil')),
              DropdownMenuItem(value: 1.0, child: Text('Normal')),
              DropdownMenuItem(value: 1.15, child: Text('Besar')),
              DropdownMenuItem(value: 1.3, child: Text('Sangat besar')),
            ],
            onChanged: (value) {
              if (value != null) {
                saveQuietly(app.settings(scale: value));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget stat(IconData icon, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: roseMain),
        SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: textDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: TextStyle(color: textSoft, fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    return MainScaffold(
      currentIndex: 3,
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 900),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  headerCard(),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: cardBox(),
                    child: Wrap(
                      spacing: 24,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceAround,
                      children: [
                        stat(Icons.receipt_long, '$totalOrders', 'Orders'),
                        stat(Icons.stars_rounded, '$loyaltyPoints', 'Points'),
                        stat(
                          Icons.favorite_rounded,
                          '${favoriteCount()}',
                          'Favorites',
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  if (message.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Text(message, style: TextStyle(color: roseDark)),
                    ),
                  if (app.uid.isNotEmpty) ...[
                    pointCard(),
                    SizedBox(height: 16),
                  ],
                  settingsCard(),
                  SizedBox(height: 16),
                  pinkButton(
                    text: 'Help / Panduan Aplikasi',
                    icon: Icons.help_outline,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        settings: RouteSettings(name: '/help'),
                        builder: (context) => HelpPage(),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  pinkButton(
                    text: 'Riwayat Pesanan',
                    icon: Icons.receipt_long,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => RiwayatPage()),
                      );
                    },
                  ),
                  SizedBox(height: 16),
                  Text(
                    '${favoriteCount()} makanan favorit',
                    style: TextStyle(color: textSoft),
                  ),
                  for (final id in app.favorites)
                    ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: fotoMakanan(foodImageOf(id)),
                        ),
                      ),
                      title: Text(
                        foodNameOf(id),
                        style: TextStyle(color: textDark),
                      ),
                      subtitle: Text(
                        formatRupiah(foodPriceOf(id)),
                        style: TextStyle(color: roseMain),
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.favorite, color: roseMain),
                        tooltip: 'Hapus dari favorit',
                        onPressed: () => saveQuietly(toggleFavorite(id)),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailMenuPage(foodId: id),
                          ),
                        );
                      },
                    ),
                  if (saveError.isNotEmpty)
                    Text(
                      'Penyimpanan belum berhasil: $saveError',
                      style: TextStyle(color: Colors.red),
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
