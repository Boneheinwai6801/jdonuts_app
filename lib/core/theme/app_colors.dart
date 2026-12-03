import 'package:flutter/painting.dart';

/// Design tokens. Values are approximations sampled by eye from the PDF:
/// replace with exact hex values from a colour picker.
abstract final class AppColors {
  static const Color primary = Color(0xFF55CFEA); // sky blue buttons
  static const Color accent = Color(0xFFF0559F); // pink: links, ring, nav pill
  static const Color badge = Color(0xFFFF7A1A); // orange badges
  static const Color textPrimary = Color(0xFF22222B);
  static const Color textSecondary = Color(0xFF6B6B76);
  static const Color transparent = Color(0x00000000);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color homeBackground = Color(0xFFEDEEF0);
  static const Color homeSky = Color(0xFFBFE5F1);
  static const Color navBlue = Color(0xFF2FBCDB);
  static const Color promoOrange = Color(0xFFFF8833);
  static const Color promoPink = Color(0xFFF9B9CF);
  static const Color disabled = Color(0xFFE6E6E6);
  static const Color error = Color(0xFFD93B3B);
  static const Color silver = Color(0xFF9AA3AD);
  static const Color gold = Color(0xFFD5A83E);
  static const Color platinum = Color(0xFF74B8CD);
  static const Color success = Color(0xFF4CAF50);

  static const LinearGradient registrationBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFBE4EE), Color(0xFFFFFFFF)],
  );
}
