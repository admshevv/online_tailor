import 'package:flutter/material.dart';

const kAppName = 'Online Tailor';
const kSeed = Color(0xFF0F4C5C);
const kGold = Color(0xFFC9A227);

// Used by the sign-in screen (always dark teal, unaffected by theme mode)
const kGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0B3642), Color(0xFF1B6B7E)],
);

const kStatusLabel = {
  'pending': 'Pending',
  'accepted': 'Accepted',
  'cutting': 'Cutting',
  'sewing': 'Sewing',
  'ready': 'Ready',
  'delivered': 'Delivered',
};

const kStatusColor = {
  'pending': Color(0xFFD97706),
  'accepted': Color(0xFF2563EB),
  'cutting': Color(0xFF7C3AED),
  'sewing': Color(0xFFDB2777),
  'ready': Color(0xFF16A34A),
  'delivered': Color(0xFF64748B),
};

const kStatusIcon = {
  'pending': Icons.hourglass_top_rounded,
  'accepted': Icons.thumb_up_alt_rounded,
  'cutting': Icons.content_cut_rounded,
  'sewing': Icons.checkroom_rounded,
  'ready': Icons.inventory_2_rounded,
  'delivered': Icons.local_shipping_rounded,
};

// True dark charcoal palette (not blue)
class DarkPalette {
  static const bg = Color(0xFF121212);
  static const card = Color(0xFF1E1E1E);
  static const border = Color(0xFF2E2E2E);
  static const text = Color(0xFFE8E8E8);
  static const subtext = Color(0xFFA0A0A0);
}

ThemeData buildTheme({bool dark = false}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: kSeed,
    brightness: dark ? Brightness.dark : Brightness.light,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Poppins',
  );

  final bg = dark ? DarkPalette.bg : const Color(0xFFF3F5F8);
  final card = dark ? DarkPalette.card : Colors.white;
  final text = dark ? DarkPalette.text : const Color(0xFF111827);
  final line = dark ? DarkPalette.border : const Color(0xFFE2E8F0);

  OutlineInputBorder ob(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: c, width: w),
  );

  return base.copyWith(
    scaffoldBackgroundColor: bg,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      indicatorColor: kSeed.withAlpha(70),
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: dark ? DarkPalette.text : const Color(0xFF111827),
        ),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: text,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: text,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: ob(line),
      enabledBorder: ob(line),
      focusedBorder: ob(kSeed, 1.6),
      errorBorder: ob(Colors.red.shade400),
      focusedErrorBorder: ob(Colors.red.shade400, 1.6),
      labelStyle: TextStyle(color: dark ? DarkPalette.subtext : null),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
    ),
    textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),
  );
}
