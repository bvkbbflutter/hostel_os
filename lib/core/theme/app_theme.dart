import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  AppColorScheme — ThemeExtension holding every semantic color token.
//  Screens call AppColorScheme.of(context).primary etc.
//  AppColors keeps backward-compat static consts (blue light-mode defaults)
//  for const contexts; dynamic screens use final c = AppColorScheme.of(ctx).
// ─────────────────────────────────────────────────────────────────────────────
class AppColorScheme extends ThemeExtension<AppColorScheme> {
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color accent;
  final Color success;
  final Color successLight;
  final Color warning;
  final Color warningLight;
  final Color error;
  final Color errorLight;
  final Color info;
  final Color infoLight;
  final Color rentPaid;
  final Color rentPaidBg;
  final Color rentPending;
  final Color rentPendingBg;
  final Color rentOverdue;
  final Color rentOverdueBg;
  final Color rentPartial;
  final Color rentPartialBg;
  final Color rentWaived;
  final Color rentWaivedBg;
  final Color bedAvailable;
  final Color bedOccupied;
  final Color bedReserved;
  final Color bedMaintenance;
  final Color bedBlocked;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textOnPrimary;

  const AppColorScheme({
    required this.primary, required this.primaryDark, required this.primaryLight, required this.accent,
    required this.success, required this.successLight, required this.warning, required this.warningLight,
    required this.error, required this.errorLight, required this.info, required this.infoLight,
    required this.rentPaid, required this.rentPaidBg, required this.rentPending, required this.rentPendingBg,
    required this.rentOverdue, required this.rentOverdueBg, required this.rentPartial, required this.rentPartialBg,
    required this.rentWaived, required this.rentWaivedBg,
    required this.bedAvailable, required this.bedOccupied, required this.bedReserved,
    required this.bedMaintenance, required this.bedBlocked,
    required this.background, required this.surface, required this.surfaceVariant,
    required this.border, required this.divider,
    required this.textPrimary, required this.textSecondary, required this.textTertiary, required this.textOnPrimary,
  });

  static AppColorScheme of(BuildContext context) =>
      Theme.of(context).extension<AppColorScheme>()!;

  @override
  AppColorScheme copyWith({
    Color? primary, Color? primaryDark, Color? primaryLight, Color? accent,
    Color? success, Color? successLight, Color? warning, Color? warningLight,
    Color? error, Color? errorLight, Color? info, Color? infoLight,
    Color? rentPaid, Color? rentPaidBg, Color? rentPending, Color? rentPendingBg,
    Color? rentOverdue, Color? rentOverdueBg, Color? rentPartial, Color? rentPartialBg,
    Color? rentWaived, Color? rentWaivedBg,
    Color? bedAvailable, Color? bedOccupied, Color? bedReserved, Color? bedMaintenance, Color? bedBlocked,
    Color? background, Color? surface, Color? surfaceVariant, Color? border, Color? divider,
    Color? textPrimary, Color? textSecondary, Color? textTertiary, Color? textOnPrimary,
  }) => AppColorScheme(
    primary: primary ?? this.primary, primaryDark: primaryDark ?? this.primaryDark,
    primaryLight: primaryLight ?? this.primaryLight, accent: accent ?? this.accent,
    success: success ?? this.success, successLight: successLight ?? this.successLight,
    warning: warning ?? this.warning, warningLight: warningLight ?? this.warningLight,
    error: error ?? this.error, errorLight: errorLight ?? this.errorLight,
    info: info ?? this.info, infoLight: infoLight ?? this.infoLight,
    rentPaid: rentPaid ?? this.rentPaid, rentPaidBg: rentPaidBg ?? this.rentPaidBg,
    rentPending: rentPending ?? this.rentPending, rentPendingBg: rentPendingBg ?? this.rentPendingBg,
    rentOverdue: rentOverdue ?? this.rentOverdue, rentOverdueBg: rentOverdueBg ?? this.rentOverdueBg,
    rentPartial: rentPartial ?? this.rentPartial, rentPartialBg: rentPartialBg ?? this.rentPartialBg,
    rentWaived: rentWaived ?? this.rentWaived, rentWaivedBg: rentWaivedBg ?? this.rentWaivedBg,
    bedAvailable: bedAvailable ?? this.bedAvailable, bedOccupied: bedOccupied ?? this.bedOccupied,
    bedReserved: bedReserved ?? this.bedReserved, bedMaintenance: bedMaintenance ?? this.bedMaintenance,
    bedBlocked: bedBlocked ?? this.bedBlocked,
    background: background ?? this.background, surface: surface ?? this.surface,
    surfaceVariant: surfaceVariant ?? this.surfaceVariant, border: border ?? this.border,
    divider: divider ?? this.divider, textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary, textTertiary: textTertiary ?? this.textTertiary,
    textOnPrimary: textOnPrimary ?? this.textOnPrimary,
  );

  @override
  AppColorScheme lerp(AppColorScheme? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColorScheme(
      primary: l(primary, other.primary), primaryDark: l(primaryDark, other.primaryDark),
      primaryLight: l(primaryLight, other.primaryLight), accent: l(accent, other.accent),
      success: l(success, other.success), successLight: l(successLight, other.successLight),
      warning: l(warning, other.warning), warningLight: l(warningLight, other.warningLight),
      error: l(error, other.error), errorLight: l(errorLight, other.errorLight),
      info: l(info, other.info), infoLight: l(infoLight, other.infoLight),
      rentPaid: l(rentPaid, other.rentPaid), rentPaidBg: l(rentPaidBg, other.rentPaidBg),
      rentPending: l(rentPending, other.rentPending), rentPendingBg: l(rentPendingBg, other.rentPendingBg),
      rentOverdue: l(rentOverdue, other.rentOverdue), rentOverdueBg: l(rentOverdueBg, other.rentOverdueBg),
      rentPartial: l(rentPartial, other.rentPartial), rentPartialBg: l(rentPartialBg, other.rentPartialBg),
      rentWaived: l(rentWaived, other.rentWaived), rentWaivedBg: l(rentWaivedBg, other.rentWaivedBg),
      bedAvailable: l(bedAvailable, other.bedAvailable), bedOccupied: l(bedOccupied, other.bedOccupied),
      bedReserved: l(bedReserved, other.bedReserved), bedMaintenance: l(bedMaintenance, other.bedMaintenance),
      bedBlocked: l(bedBlocked, other.bedBlocked),
      background: l(background, other.background), surface: l(surface, other.surface),
      surfaceVariant: l(surfaceVariant, other.surfaceVariant), border: l(border, other.border),
      divider: l(divider, other.divider), textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary), textTertiary: l(textTertiary, other.textTertiary),
      textOnPrimary: l(textOnPrimary, other.textOnPrimary),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  AppColors — static const fallback (blue light defaults) + context accessor
// ─────────────────────────────────────────────────────────────────────────────
class AppColors {
  AppColors._();
  static AppColorScheme of(BuildContext ctx) => AppColorScheme.of(ctx);

  static const Color primary        = Color(0xFF2563EB);
  static const Color primaryDark    = Color(0xFF1D4ED8);
  static const Color primaryLight   = Color(0xFF93C5FD);
  static const Color accent         = Color(0xFF0EA5E9);
  static const Color success        = Color(0xFF16A34A);
  static const Color successLight   = Color(0xFFDCFCE7);
  static const Color warning        = Color(0xFFD97706);
  static const Color warningLight   = Color(0xFFFEF3C7);
  static const Color error          = Color(0xFFDC2626);
  static const Color errorLight     = Color(0xFFFEE2E2);
  static const Color info           = Color(0xFF0891B2);
  static const Color infoLight      = Color(0xFFE0F2FE);
  static const Color rentPaid       = Color(0xFF16A34A);
  static const Color rentPaidBg     = Color(0xFFDCFCE7);
  static const Color rentPending    = Color(0xFFD97706);
  static const Color rentPendingBg  = Color(0xFFFEF3C7);
  static const Color rentOverdue    = Color(0xFFDC2626);
  static const Color rentOverdueBg  = Color(0xFFFEE2E2);
  static const Color rentPartial    = Color(0xFF7C3AED);
  static const Color rentPartialBg  = Color(0xFFEDE9FE);
  static const Color rentWaived     = Color(0xFF0891B2);
  static const Color rentWaivedBg   = Color(0xFFE0F2FE);
  static const Color bedAvailable   = Color(0xFF16A34A);
  static const Color bedOccupied    = Color(0xFFDC2626);
  static const Color bedReserved    = Color(0xFFD97706);
  static const Color bedMaintenance = Color(0xFF6B7280);
  static const Color bedBlocked     = Color(0xFF374151);
  static const Color background     = Color(0xFFF8FAFC);
  static const Color surface        = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color border         = Color(0xFFE2E8F0);
  static const Color divider        = Color(0xFFE2E8F0);
  static const Color textPrimary    = Color(0xFF0F172A);
  static const Color textSecondary  = Color(0xFF475569);
  static const Color textTertiary   = Color(0xFF94A3B8);
  static const Color textOnPrimary  = Color(0xFFFFFFFF);
}

// ─────────────────────────────────────────────────────────────────────────────
//  Shared semantic constants (same across all palettes & both modes)
// ─────────────────────────────────────────────────────────────────────────────
const _green  = Color(0xFF16A34A); const _greenBg  = Color(0xFFDCFCE7);
const _amber  = Color(0xFFD97706); const _amberBg  = Color(0xFFFEF3C7);
const _red    = Color(0xFFDC2626); const _redBg    = Color(0xFFFEE2E2);
const _cyan   = Color(0xFF0891B2); const _cyanBg   = Color(0xFFE0F2FE);
const _violet = Color(0xFF7C3AED); const _violetBg = Color(0xFFEDE9FE);

// ─────────────────────────────────────────────────────────────────────────────
//  Palette factories
// ─────────────────────────────────────────────────────────────────────────────
AppColorScheme _light(Color p, Color pDark, Color pLight, Color accent) =>
    AppColorScheme(
      primary: p, primaryDark: pDark, primaryLight: pLight, accent: accent,
      success: _green,  successLight: _greenBg,
      warning: _amber,  warningLight: _amberBg,
      error: _red,      errorLight: _redBg,
      info: _cyan,      infoLight: _cyanBg,
      rentPaid: _green,   rentPaidBg: _greenBg,
      rentPending: _amber, rentPendingBg: _amberBg,
      rentOverdue: _red,  rentOverdueBg: _redBg,
      rentPartial: _violet, rentPartialBg: _violetBg,
      rentWaived: _cyan,  rentWaivedBg: _cyanBg,
      bedAvailable: _green, bedOccupied: _red, bedReserved: _amber,
      bedMaintenance: const Color(0xFF6B7280), bedBlocked: const Color(0xFF374151),
      background: const Color(0xFFF8FAFC), surface: const Color(0xFFFFFFFF),
      surfaceVariant: const Color(0xFFF1F5F9), border: const Color(0xFFE2E8F0),
      divider: const Color(0xFFE2E8F0),
      textPrimary: const Color(0xFF0F172A), textSecondary: const Color(0xFF475569),
      textTertiary: const Color(0xFF94A3B8), textOnPrimary: Colors.white,
    );

AppColorScheme _dark(Color p, Color pDark, Color pLight, Color accent) =>
    AppColorScheme(
      primary: p, primaryDark: pDark, primaryLight: pLight, accent: accent,
      success: const Color(0xFF4ADE80),  successLight: const Color(0xFF14532D),
      warning: const Color(0xFFFBBF24),  warningLight: const Color(0xFF78350F),
      error:   const Color(0xFFF87171),  errorLight: const Color(0xFF7F1D1D),
      info:    const Color(0xFF38BDF8),  infoLight: const Color(0xFF0C4A6E),
      rentPaid: const Color(0xFF4ADE80),     rentPaidBg: const Color(0xFF14532D),
      rentPending: const Color(0xFFFBBF24),  rentPendingBg: const Color(0xFF78350F),
      rentOverdue: const Color(0xFFF87171),  rentOverdueBg: const Color(0xFF7F1D1D),
      rentPartial: const Color(0xFFA78BFA),  rentPartialBg: const Color(0xFF4C1D95),
      rentWaived: const Color(0xFF38BDF8),   rentWaivedBg: const Color(0xFF0C4A6E),
      bedAvailable: const Color(0xFF4ADE80), bedOccupied: const Color(0xFFF87171),
      bedReserved: const Color(0xFFFBBF24),  bedMaintenance: const Color(0xFF9CA3AF),
      bedBlocked: const Color(0xFF6B7280),
      background: const Color(0xFF0B1120), surface: const Color(0xFF141E2E),
      surfaceVariant: const Color(0xFF1E2D42), border: const Color(0xFF263348),
      divider: const Color(0xFF1E2D42),
      textPrimary: const Color(0xFFF1F5F9), textSecondary: const Color(0xFF94A3B8),
      textTertiary: const Color(0xFF475569), textOnPrimary: Colors.white,
    );

// ─────────────────────────────────────────────────────────────────────────────
//  AppThemePalette model
// ─────────────────────────────────────────────────────────────────────────────
class AppThemePalette {
  final String id;
  final String name;
  final String emoji;
  final AppColorScheme light;
  final AppColorScheme dark;
  const AppThemePalette({required this.id, required this.name,
      required this.emoji, required this.light, required this.dark});
}

// ─────────────────────────────────────────────────────────────────────────────
//  6 Built-in palettes
// ─────────────────────────────────────────────────────────────────────────────
final blueTheme = AppThemePalette(
  id: 'blue', name: 'Ocean Blue', emoji: '🔵',
  light: _light(const Color(0xFF2563EB), const Color(0xFF1D4ED8), const Color(0xFF93C5FD), const Color(0xFF0EA5E9)),
  dark:  _dark (const Color(0xFF60A5FA), const Color(0xFF3B82F6), const Color(0xFF1D4ED8), const Color(0xFF38BDF8)),
);

final purpleTheme = AppThemePalette(
  id: 'purple', name: 'Royal Purple', emoji: '💜',
  light: _light(const Color(0xFF7C3AED), const Color(0xFF6D28D9), const Color(0xFFC4B5FD), const Color(0xFF8B5CF6)),
  dark:  _dark (const Color(0xFFA78BFA), const Color(0xFF8B5CF6), const Color(0xFF6D28D9), const Color(0xFFDDD6FE)),
);

final greenTheme = AppThemePalette(
  id: 'green', name: 'Forest Green', emoji: '🌿',
  light: _light(const Color(0xFF059669), const Color(0xFF047857), const Color(0xFF6EE7B7), const Color(0xFF10B981)),
  dark:  _dark (const Color(0xFF34D399), const Color(0xFF10B981), const Color(0xFF065F46), const Color(0xFF6EE7B7)),
);

final orangeTheme = AppThemePalette(
  id: 'orange', name: 'Sunset Orange', emoji: '🟠',
  light: _light(const Color(0xFFEA580C), const Color(0xFFC2410C), const Color(0xFFFDBA74), const Color(0xFFF97316)),
  dark:  _dark (const Color(0xFFFB923C), const Color(0xFFF97316), const Color(0xFF7C2D12), const Color(0xFFFDBA74)),
);

final roseTheme = AppThemePalette(
  id: 'rose', name: 'Rose Pink', emoji: '🌸',
  light: _light(const Color(0xFFE11D48), const Color(0xFFBE123C), const Color(0xFFFDA4AF), const Color(0xFFF43F5E)),
  dark:  _dark (const Color(0xFFFB7185), const Color(0xFFF43F5E), const Color(0xFF881337), const Color(0xFFFDA4AF)),
);

final slateTheme = AppThemePalette(
  id: 'slate', name: 'Midnight Slate', emoji: '🌑',
  light: _light(const Color(0xFF334155), const Color(0xFF1E293B), const Color(0xFF94A3B8), const Color(0xFF64748B)),
  dark:  _dark (const Color(0xFF94A3B8), const Color(0xFF64748B), const Color(0xFF334155), const Color(0xFFCBD5E1)),
);

final List<AppThemePalette> allThemePalettes = [
  blueTheme, purpleTheme, greenTheme, orangeTheme, roseTheme, slateTheme,
];

AppThemePalette paletteById(String id) =>
    allThemePalettes.firstWhere((p) => p.id == id, orElse: () => blueTheme);

// ─────────────────────────────────────────────────────────────────────────────
//  AppTheme — builds ThemeData from an AppColorScheme
// ─────────────────────────────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static ThemeData build(AppColorScheme c, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      extensions: [c],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.primary, onPrimary: c.textOnPrimary,
        secondary: c.accent, onSecondary: c.textOnPrimary,
        error: c.error, onError: Colors.white,
        background: c.background, onBackground: c.textPrimary,
        surface: c.surface, onSurface: c.textPrimary,
        surfaceVariant: c.surfaceVariant, onSurfaceVariant: c.textSecondary,
        outline: c.border,
      ),
      scaffoldBackgroundColor: c.background,
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface, foregroundColor: c.textPrimary,
        elevation: 0, scrolledUnderElevation: 1, shadowColor: c.border,
        centerTitle: false,
        titleTextStyle: TextStyle(color: c.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
        iconTheme: IconThemeData(color: c.textPrimary),
        actionsIconTheme: IconThemeData(color: c.textSecondary),
      ),
      cardTheme: CardThemeData(
        color: c.surface, elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.border),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary, foregroundColor: c.textOnPrimary,
          elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primary, side: BorderSide(color: c.primary),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: c.primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: c.surfaceVariant,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.primary, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.error)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(color: c.textSecondary),
        hintStyle: TextStyle(color: c.textTertiary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? c.primary : c.textTertiary),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? c.primaryLight : c.surfaceVariant),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? c.primary : Colors.transparent),
        side: BorderSide(color: c.border, width: 2),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceVariant,
        selectedColor: c.primaryLight.withOpacity(0.5),
        labelStyle: TextStyle(color: c.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide(color: c.border),
      ),
      dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        textColor: c.textPrimary,
        iconColor: c.textSecondary,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: TextStyle(color: c.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
        contentTextStyle: TextStyle(color: c.textSecondary, fontSize: 14),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10), side: BorderSide(color: c.border),
        ),
        textStyle: TextStyle(color: c.textPrimary, fontSize: 14),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? c.surfaceVariant : c.textPrimary,
        contentTextStyle: TextStyle(color: isDark ? c.textPrimary : Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.primary, foregroundColor: c.textOnPrimary, elevation: 2,
      ),
    );
  }
}
