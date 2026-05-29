import 'package:flutter/material.dart';

class AppTheme {
  // Palette inspirée des couleurs du Maroc
  // Drapeau: rouge vif + vert émeraude
  static const primaryColor = Color(0xFFC1272D); // rouge marocain
  static const secondaryColor = Color(0xFF006233); // vert étoile
  static const accentColor = Color(0xFFF1C232); // or chaud pour accents
  static const bgColor = Color(0xFFF8F0E6); // beige doux pour fonds

  // Versions claires / légères utilisées pour les badges / fonds
  static final primaryLight = primaryColor.withOpacity(0.06);
  static final secondaryLight = secondaryColor.withOpacity(0.06);
  static final accentLight = accentColor.withOpacity(0.08);

  static ThemeData lightTheme() => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: secondaryColor,
        ),
        scaffoldBackgroundColor: bgColor,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        useMaterial3: true,
      );

  static ThemeData darkTheme() => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: secondaryColor,
        ),
        scaffoldBackgroundColor: const Color(0xFF141313),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF231E1A),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        useMaterial3: true,
      );
}