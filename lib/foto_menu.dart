import 'package:flutter/material.dart';

import 'data.dart';

// Menampilkan foto dari folder assets/images/ milik user.
Widget fotoMakanan(String assetPath) {
  return Image.asset(
    assetPath,
    width: double.infinity,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      return Container(
        color: pinkSoft,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cake_rounded, color: roseMain, size: 38),
            SizedBox(height: 4),
            Text(
              'Foto belum tersedia',
              style: TextStyle(
                fontSize: 10,
                color: roseDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    },
  );
}
