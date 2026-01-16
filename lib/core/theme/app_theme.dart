import 'package:flutter/material.dart';

class AppTheme {
  // IntelliJ New UI Dark Palette
  static const Color background = Color(0xFF1E1F22);
  static const Color surface = Color(0xFF2B2D30); // Panels, Cards
  static const Color border = Color(0xFF4E5155); // Borders, Separators
  static const Color primaryBlue = Color(0xFF3574F0); // IntelliJ Blue (Accent)

  static const Color textPrimary = Color(0xFFDFE1E5);
  static const Color textSecondary = Color(0xFFAEB3C0); // Comments/Secondary

  // Syntax Colors (Darcula / New UI inspired)
  static const Color syntaxKeyword = Color(0xFFCC7832); // Orange
  static const Color syntaxString = Color(0xFF6A8759); // Green
  static const Color syntaxNumber = Color(0xFF6897BB); // Blue
  static const Color syntaxClass = Color(0xFFA9B7C6); // White/Grey
  static const Color syntaxComment = Color(0xFF808080); // Grey

  // Category Colors (Muted, functional)
  static const Map<String, Color> categoryColors = {
    'trigonometry': Color(0xFF568AF2), // Blue
    'radicals': Color(0xFFC77DBB), // Purple
    'exponential': Color(0xFF6A8759), // Green
    'hyperbolic': Color(0xFFCC7832), // Orange
    'integration': Color(0xFFCF514E), // Red
    'games': Color(0xFFE8BB00), // Yellow
  };

  // Legacy Color Palette (Restored for compatibility)
  static const Color primaryDark = background;
  static const Color surfaceDark = surface;
  static const Color cardDark = surface;

  static const Color accentPurple = Color(0xFFC77DBB); // Muted Purple
  static const Color accentCyan = Color(0xFF3574F0); // Use Blue as main accent
  static const Color accentPink = Color(0xFFCF514E); // Muted Red
  static const Color accentRed = Color(0xFFF75464);
  static const Color accentGreen = Color(0xFF6A8759); // Muted Green
  static const Color accentOrange = Color(0xFFCC7832); // Muted Orange
  static const Color accentYellow = Color(0xFFE8BB00); // Muted Yellow

  // Text Styles (Legacy aliased to new styles)
  static TextStyle get mathFont => codeFont;

  // Legacy Glass Card (Replaced with new Bordered Card style)
  static BoxDecoration glassCard({Color? borderColor}) {
    return BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: borderColor?.withValues(alpha: 0.5) ?? border,
        width: 1,
      ),
    );
  }

  // Gradient backgrounds (Legacy preserved but muted)
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [background, background], // Flat background now
  );

  static LinearGradient categoryGradient(String category) {
    // Return flat or very subtle gradient for compatibility
    final color = categoryColors[category] ?? accentPurple;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
    );
  }

  // ThemeData
  static TextStyle get headingLarge => const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    fontFamily: 'Inter',
  );

  static TextStyle get headingMedium => const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    fontFamily: 'Inter',
  );

  static TextStyle get headingSmall => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    fontFamily: 'Inter',
  );

  static TextStyle get bodyLarge =>
      const TextStyle(fontSize: 14, color: textPrimary, fontFamily: 'Inter');

  static TextStyle get bodyMedium => const TextStyle(
    fontSize: 13, // Slightly smaller standard UI font
    color: textSecondary,
    fontFamily: 'Inter',
  );

  static TextStyle get codeFont => const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    fontFamily: 'Monospace',
  );

  // ThemeData
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primaryBlue,
        secondary: primaryBlue,
        surface: surface,
        error: Color(0xFFF75464),
        onSurface: textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: headingMedium,
        iconTheme: const IconThemeData(color: textSecondary),
        shape: const Border(
          bottom: BorderSide(color: border, width: 1),
        ), // Header border
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: border),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ), // Sharp buttons
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        hintStyle: bodyMedium,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        side: const BorderSide(color: border),
        labelStyle: bodyMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      textTheme: TextTheme(
        headlineLarge: headingLarge,
        headlineMedium: headingMedium,
        headlineSmall: headingSmall,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
      ),
    );
  }
}
