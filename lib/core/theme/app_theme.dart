import 'package:flutter/material.dart';

/// Qodex Software Theme
/// Professional dark navy + vibrant electric blue palette
class AppTheme {
  // ── Qodex Brand Colors ─────────────────────────────────────────
  static const Color primaryDark    = Color(0xFF0D1B2A);   // Deep navy
  static const Color primaryBlue    = Color(0xFF1565C0);   // Qodex blue
  static const Color accentBlue     = Color(0xFF1E88E5);   // Bright accent
  static const Color electricBlue   = Color(0xFF2979FF);   // Electric highlight
  static const Color white          = Color(0xFFFFFFFF);
  static const Color lightGrey      = Color(0xFFF4F6F9);
  static const Color cardWhite      = Color(0xFFFFFFFF);
  static const Color textDark       = Color(0xFF0D1B2A);
  static const Color textGrey       = Color(0xFF64748B);
  static const Color textLight      = Color(0xFF94A3B8);
  static const Color success        = Color(0xFF10B981);
  static const Color warning        = Color(0xFFF59E0B);
  static const Color error          = Color(0xFFEF4444);
  static const Color info           = Color(0xFF3B82F6);
  static const Color dividerColor   = Color(0xFFE2E8F0);

  // ── Gradient Definitions ───────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D1B2A), Color(0xFF1565C0)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1565C0), Color(0xFF2979FF)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF059669), Color(0xFF10B981)],
  );

  // ── Theme Data ────────────────────────────────────────────────
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        secondary: electricBlue,
        surface: cardWhite,
        background: lightGrey,
        error: error,
        onPrimary: white,
        onSecondary: white,
        onSurface: textDark,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryDark,
        foregroundColor: white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: white, size: 22),
        titleTextStyle: const TextStyle(
          color: white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
        toolbarHeight: 58,
      ),
      cardTheme: CardThemeData(
        color: cardWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.black.withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade100, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: const TextStyle(color: textGrey, fontSize: 14),
        hintStyle: const TextStyle(color: textLight, fontSize: 14),
        errorStyle: const TextStyle(color: error, fontSize: 12),
        prefixIconColor: textGrey,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
          disabledBackgroundColor: Color(0xFFCBD5E1),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryBlue,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryDark,
          side: const BorderSide(color: primaryBlue, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge:  TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: textDark),
        displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: textDark),
        displaySmall:  TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: textDark),
        headlineMedium:TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: textDark),
        headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textDark),
        titleLarge:    TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: textDark),
        titleMedium:   TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textDark),
        titleSmall:    TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textDark),
        bodyLarge:     TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: textDark),
        bodyMedium:    TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: textGrey),
        bodySmall:     TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: textLight),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: primaryDark,
        contentTextStyle: const TextStyle(color: white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
      ),
      dividerTheme: const DividerThemeData(
        color: dividerColor,
        thickness: 1,
        space: 1,
      ),
      scaffoldBackgroundColor: lightGrey,
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryBlue,
        linearTrackColor: Color(0xFFE2E8F0),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: white,
        selectedItemColor: primaryBlue,
        unselectedItemColor: textGrey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w400),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: lightGrey,
        selectedColor: primaryBlue.withOpacity(0.12),
        labelStyle: const TextStyle(fontSize: 12, color: textDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide(color: Colors.grey.shade200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  // ── Decoration Helpers ─────────────────────────────────────────
  static BoxDecoration cardDecoration({double radius = 16}) {
    return BoxDecoration(
      color: cardWhite,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.grey.shade100),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  static BoxDecoration get gradientDecoration {
    return BoxDecoration(
      gradient: primaryGradient,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: primaryDark.withOpacity(0.3),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static BoxDecoration coloredCardDecoration(Color color, {double radius = 16}) {
    return BoxDecoration(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: color.withOpacity(0.2)),
    );
  }

  // Legacy compatibility
  static BoxDecoration get legacyCardDecoration => cardDecoration();
}
