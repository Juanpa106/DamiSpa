import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Paleta de colores principal (tipo spa)
  static const Color pinkSoft = Color.fromARGB(255, 242, 148, 200);
  static const Color pinkBright = Color.fromARGB(255, 238, 99, 251);
  static const Color blueDeep = Color.fromARGB(255, 70, 23, 243);
  static final Color whiteTransparent = Colors.white.withOpacity(0.2);

  //Degradado principal usado en fondos o botones
  static const LinearGradient mainGradient = LinearGradient(
    colors: [pinkSoft, pinkBright, blueDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // 💅 Tema global de la app
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: pinkBright,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: ColorScheme.fromSwatch().copyWith(
        primary: pinkBright,
        secondary: pinkSoft,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: blueDeep,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: pinkBright,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: pinkBright.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: blueDeep, width: 1.5),
        ),
        labelStyle: TextStyle(
          color: Colors.grey[700],
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // 🔹 Widget de ícono distintivo del spa
  static Widget spaIcon({double size = 60}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: whiteTransparent,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.spa, size: 60, color: Colors.white),
    );
  }
}
