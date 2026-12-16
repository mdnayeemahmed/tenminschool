import 'package:flutter/material.dart';

abstract final class NoticeSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const inset = 18.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const radius = 20.0;
  static const maxWidth = 560.0;
}

@immutable
class NoticeColors extends ThemeExtension<NoticeColors> {
  const NoticeColors({
    required this.cardBorder,
    required this.readBorder,
    required this.readTitle,
    required this.readDetails,
    required this.placeholder,
    required this.readIconBackground,
  });

  final Color cardBorder;
  final Color readBorder;
  final Color readTitle;
  final Color readDetails;
  final Color placeholder;
  final Color readIconBackground;

  @override
  NoticeColors copyWith({
    Color? cardBorder,
    Color? readBorder,
    Color? readTitle,
    Color? readDetails,
    Color? placeholder,
    Color? readIconBackground,
  }) => NoticeColors(
    cardBorder: cardBorder ?? this.cardBorder,
    readBorder: readBorder ?? this.readBorder,
    readTitle: readTitle ?? this.readTitle,
    readDetails: readDetails ?? this.readDetails,
    placeholder: placeholder ?? this.placeholder,
    readIconBackground: readIconBackground ?? this.readIconBackground,
  );

  @override
  NoticeColors lerp(NoticeColors? other, double t) {
    if (other == null) return this;
    return NoticeColors(
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      readBorder: Color.lerp(readBorder, other.readBorder, t)!,
      readTitle: Color.lerp(readTitle, other.readTitle, t)!,
      readDetails: Color.lerp(readDetails, other.readDetails, t)!,
      placeholder: Color.lerp(placeholder, other.placeholder, t)!,
      readIconBackground: Color.lerp(
        readIconBackground,
        other.readIconBackground,
        t,
      )!,
    );
  }
}

ThemeData noticeTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF0891B2),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFF76D6EA) : const Color(0xFF0788A4),
        onPrimary: dark ? const Color(0xFF062C36) : Colors.white,
        primaryContainer: dark
            ? const Color(0xFF203C47)
            : const Color(0xFFD9EDF1),
        onPrimaryContainer: dark
            ? const Color(0xFFA0CDD6)
            : const Color(0xFF536C74),
        surface: dark ? const Color(0xFF151C25) : Colors.white,
        onSurface: dark ? const Color(0xFFF0F3F7) : const Color(0xFF19212C),
        onSurfaceVariant: dark
            ? const Color(0xFFBEC8D4)
            : const Color(0xFF697281),
        outline: dark ? const Color(0xFF8D98A7) : const Color(0xFF858B97),
        outlineVariant: dark
            ? const Color(0xFF414C5D)
            : const Color(0xFFDFE2E6),
        errorContainer: dark
            ? const Color(0xFF522E35)
            : const Color(0xFFFBE6E4),
      );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  return base.copyWith(
    extensions: [
      NoticeColors(
        cardBorder: scheme.outlineVariant,
        readBorder: dark ? const Color(0xFF303845) : const Color(0xFFECEEF0),
        readTitle: dark ? const Color(0xFFA2A9B5) : const Color(0xFF747781),
        readDetails: dark ? const Color(0xFF959DAA) : const Color(0xFF757B85),
        placeholder: dark ? const Color(0xFF394454) : const Color(0xFFDCE0E9),
        readIconBackground: dark
            ? const Color(0xFF202F39)
            : const Color(0xFFF0F7F9),
      ),
    ],
    textTheme: base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontSize: 27,
        height: 1.14,
        fontWeight: FontWeight.w800,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 22,
        height: 1.20,
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontSize: 25,
        height: 1.17,
        fontWeight: FontWeight.w800,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontSize: 20,
        height: 1.27,
        letterSpacing: 0,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontSize: 20,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
    ),
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      toolbarHeight: 54,
      centerTitle: false,
      titleSpacing: NoticeSpacing.inset,
      titleTextStyle: base.textTheme.headlineSmall?.copyWith(
        color: scheme.onSurface,
        fontSize: 27,
        fontWeight: FontWeight.w800,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: dark ? const Color(0xFF303B4C) : const Color(0xFF222A39),
      contentTextStyle: const TextStyle(
        fontSize: 19,
        height: 1.2,
        color: Colors.white,
      ),
      actionTextColor: const Color(0xFFFFC278),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NoticeSpacing.radius),
      ),
    ),
  );
}
