import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Haven palette — refined monochrome: white, greys and near-black.
/// Names are kept from the original palette so every screen picks the
/// new look up automatically: "sage" is now the primary ink tone.
class HavenColors {
  static const sage = Color(0xFF0B1020); // primary (night navy)
  static const amber = Color(0xFFF2A93B); // brand accent
  static const sageDark = Color(0xFF070B16); // deepest navy
  static const sageDeep = Color(0xFF111833);
  static const sageSoft = Color(0xFFEEF0F6); // soft navy tint
  static const sand = Color(0xFFD98E1F); // deep amber – stars etc.
  static const sandLight = Color(0xFFFCD38A);
  static const sandSoft = Color(0xFFFFF4E0);
  static const cream = Color(0xFFFAFAFA); // page background
  static const surface = Colors.white;
  static const ink = Color(0xFF0B1020);
  static const muted = Color(0xFF5F6068);
  static const faint = Color(0xFFA1A1AA);
  static const border = Color(0xFFE7E7EA);

  // Status tones stay within the greyscale; only "declined" keeps a
  // very muted red so errors are still recognisable at a glance.
  static const pending = Color(0xFF71717A);
  static const accepted = Color(0xFF0B1020);
  static const declined = Color(0xFFA1403A);
  static const completed = Color(0xFF52525B);

  /// Very soft elevation used on cards and floating elements.
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.03),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 20,
      spreadRadius: -8,
      offset: const Offset(0, 8),
    ),
  ];
}

/// Spacing scale (8pt grid).
class Gap {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 28.0;
  static const page = 20.0;
}

class AppTheme {
  /// [useGoogleFonts] is turned off in widget tests, where network fonts
  /// are unavailable; the theme then uses the font families supplied there.
  static ThemeData light({bool useGoogleFonts = true}) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: HavenColors.sage,
        primary: HavenColors.sage,
        onPrimary: Colors.white,
        secondary: HavenColors.sand,
        surface: HavenColors.surface,
        onSurface: HavenColors.ink,
        error: HavenColors.declined,
        outline: HavenColors.border,
      ),
      scaffoldBackgroundColor: HavenColors.cream,
      splashFactory: InkRipple.splashFactory,
    );

    TextStyle serif(double size, {FontWeight weight = FontWeight.w600}) =>
        useGoogleFonts
        ? GoogleFonts.inter(
            fontSize: size,
            fontWeight: weight,
            color: HavenColors.ink,
            letterSpacing: -0.03 * size,
            height: 1.15,
          )
        : TextStyle(
            fontFamily: 'Inter',
            fontSize: size,
            fontWeight: weight,
            color: HavenColors.ink,
            letterSpacing: -0.03 * size,
            height: 1.15,
          );

    // Component themes replace the default text style, so each one needs the
    // font named or it falls back to the platform font.
    TextStyle ui(double size, FontWeight weight, [Color? color]) =>
        useGoogleFonts
        ? GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color)
        : TextStyle(
            fontFamily: 'Inter',
            fontSize: size,
            fontWeight: weight,
            color: color,
          );

    final body =
        (useGoogleFonts
                ? GoogleFonts.interTextTheme(base.textTheme)
                : base.textTheme.apply(fontFamily: 'Inter'))
            .apply(bodyColor: HavenColors.ink, displayColor: HavenColors.ink);

    final text = body.copyWith(
      displaySmall: serif(34, weight: FontWeight.w700),
      headlineMedium: serif(28, weight: FontWeight.w700),
      headlineSmall: serif(23, weight: FontWeight.w700),
      titleLarge: body.titleLarge?.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: body.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: body.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: body.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: body.bodyMedium?.copyWith(fontSize: 14.5, height: 1.45),
      bodySmall: body.bodySmall?.copyWith(
        fontSize: 12.5,
        color: HavenColors.muted,
        height: 1.4,
      ),
      labelLarge: body.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
      labelSmall: body.labelSmall?.copyWith(
        fontSize: 12,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w700,
        color: HavenColors.muted,
      ),
    );

    // Every themed button gently shrinks its label while pressed.
    Widget pressEffect(
      BuildContext context,
      Set<WidgetState> states,
      Widget? child,
    ) => AnimatedScale(
      scale:
          states.contains(WidgetState.pressed) &&
              !MediaQuery.disableAnimationsOf(context)
          ? 0.92
          : 1,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      child: child,
    );

    final r16 = BorderRadius.circular(14);
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: r16,
      borderSide: BorderSide(color: c, width: w),
    );

    return base.copyWith(
      textTheme: text,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: HavenColors.cream,
        surfaceTintColor: Colors.transparent,
        foregroundColor: HavenColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 4,
        titleTextStyle: serif(20),
        iconTheme: const IconThemeData(color: HavenColors.ink, size: 22),
      ),
      cardTheme: CardThemeData(
        color: HavenColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: HavenColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: HavenColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: border(HavenColors.border),
        enabledBorder: border(HavenColors.border),
        focusedBorder: border(HavenColors.ink, 1.4),
        errorBorder: border(HavenColors.declined),
        focusedErrorBorder: border(HavenColors.declined, 1.6),
        labelStyle: const TextStyle(color: HavenColors.muted),
        hintStyle: const TextStyle(color: HavenColors.faint),
        prefixIconColor: HavenColors.muted,
        suffixIconColor: HavenColors.muted,
        errorStyle: const TextStyle(color: HavenColors.declined, fontSize: 12),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: HavenColors.amber,
              foregroundColor: HavenColors.ink,
              disabledBackgroundColor: HavenColors.amber.withValues(alpha: 0.45),
              disabledForegroundColor: HavenColors.ink.withValues(alpha: 0.55),
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(borderRadius: r16),
              textStyle: text.labelLarge,
              elevation: 0,
            ).copyWith(
              foregroundBuilder: pressEffect,
              overlayColor: WidgetStateProperty.all(
                Colors.white.withValues(alpha: 0.08),
              ),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: HavenColors.sageDark,
          backgroundColor: HavenColors.surface,
          minimumSize: const Size.fromHeight(54),
          side: const BorderSide(color: HavenColors.border),
          shape: RoundedRectangleBorder(borderRadius: r16),
          textStyle: text.labelLarge,
        ).copyWith(foregroundBuilder: pressEffect),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: HavenColors.sageDark,
          textStyle: ui(13, FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ).copyWith(foregroundBuilder: pressEffect),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(foregroundBuilder: pressEffect),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: HavenColors.surface,
        selectedColor: HavenColors.sageDark,
        checkmarkColor: Colors.white,
        showCheckmark: false,
        side: const BorderSide(color: HavenColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        labelStyle: ui(13, FontWeight.w600, HavenColors.ink),
        secondaryLabelStyle: ui(13, FontWeight.w600, Colors.white),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: HavenColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: HavenColors.sandSoft,
        height: 66,
        shadowColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 23,
            color: s.contains(WidgetState.selected)
                ? HavenColors.sageDark
                : HavenColors.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => ui(
            12,
            s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            s.contains(WidgetState.selected)
                ? HavenColors.sageDark
                : HavenColors.muted,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: HavenColors.sageDark,
        unselectedLabelColor: HavenColors.muted,
        indicatorColor: HavenColors.amber,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: HavenColors.border,
        labelStyle: ui(14, FontWeight.w600),
        unselectedLabelStyle: ui(14, FontWeight.w600),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: HavenColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titleTextStyle: serif(21),
        contentTextStyle: text.bodyMedium?.copyWith(color: HavenColors.muted),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: HavenColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: HavenColors.border,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: HavenColors.sageDeep,
        contentTextStyle: ui(14, FontWeight.w600, Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? HavenColors.sage
              : HavenColors.border,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dividerTheme: const DividerThemeData(color: HavenColors.border, space: 1),
      listTileTheme: ListTileThemeData(
        iconColor: HavenColors.sage,
        titleTextStyle: ui(15, FontWeight.w600, HavenColors.ink),
        subtitleTextStyle: ui(13, FontWeight.w400, HavenColors.muted),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: HavenColors.sage,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: HavenColors.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: HavenColors.ink,
        headerForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: HavenColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
    );
  }
}
