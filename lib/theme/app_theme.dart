import 'package:material_ui/material_ui.dart';

class AppTheme {
  // Core colors (Sky-blue, Navy/Blue, Mint)
  static const Color skyLight = Color(0xFFEBF6FF);
  static const Color skyMid = Color(0xFFCBE7FF);
  static const Color primaryNavy = Color(0xFF0A4D8C);
  static const Color buttonBlue = Color(0xFF0B79E5);
  static const Color mintAccent = Color(0xFF7FD3C2);
  static const Color ecoGreen = Color(0xFF2E9E6B);

  // Text & border colors
  static const Color darkText = Color(0xFF0D253F);
  static const Color mutedText = Color(0xFF4A6572);
  static const Color borderGrey = Color(0xFFD6E2EC);
  static const Color cardWhite = Colors.white;

  static const LinearGradient screenSkyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF2F9FF), skyLight, skyMid],
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: skyLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryNavy,
        primary: buttonBlue,
        surface: cardWhite,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: darkText,
          letterSpacing: -0.4,
        ),
        headlineSmall: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: darkText,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: mutedText,
          height: 1.35,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: buttonBlue, width: 1.6),
        ),
      ),
    );
  }
}
