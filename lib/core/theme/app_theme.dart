import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Builds the OkiOk Support theme for the requested brightness.
///
/// One design system, two themes: light (brand blue on light neutral
/// surfaces) and dark (light blue on graphite). No green brand color.
ThemeData buildOkiTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? OkiColors.light : OkiColors.dark;
  final isLight = brightness == Brightness.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.onPrimary,
    primaryContainer: c.primaryContainer,
    onPrimaryContainer: c.onPrimaryContainer,
    secondary: c.accent,
    onSecondary: isLight ? Colors.white : const Color(0xFF10233D),
    secondaryContainer: c.circle,
    onSecondaryContainer: c.onPrimaryContainer,
    tertiary: c.info,
    onTertiary: isLight ? Colors.white : const Color(0xFF0B1B30),
    error: c.error,
    onError: isLight ? Colors.white : const Color(0xFF2B0B0E),
    errorContainer: c.errorBg,
    onErrorContainer: c.error,
    surface: c.surface,
    onSurface: c.text,
    surfaceContainerHighest: c.surfaceHigh,
    onSurfaceVariant: c.muted,
    outline: c.outline,
    outlineVariant: c.outline.withValues(alpha: 0.5),
    shadow: Colors.black,
    scrim: c.scrim,
    inverseSurface: c.text,
    onInverseSurface: c.surface,
    inversePrimary: c.primaryContainer,
  );

  final typography = Typography.material2021(platform: TargetPlatform.android);
  final baseText = (isLight ? typography.black : typography.white)
      .apply(bodyColor: c.text, displayColor: c.text);
  final textTheme = baseText.copyWith(
    headlineMedium: baseText.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.6,
    ),
    headlineSmall: baseText.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
    ),
    titleLarge: baseText.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
    titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    titleSmall: baseText.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    bodyLarge: baseText.bodyLarge?.copyWith(height: 1.35),
    bodyMedium: baseText.bodyMedium?.copyWith(height: 1.35),
    bodySmall: baseText.bodySmall?.copyWith(color: c.muted, height: 1.3),
    labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    labelMedium: baseText.labelMedium?.copyWith(fontWeight: FontWeight.w600),
    labelSmall: baseText.labelSmall?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.2),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.surface,
    canvasColor: c.surface,
    dividerColor: c.outline.withValues(alpha: 0.45),
    textTheme: textTheme,
    extensions: [c],
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: c.surface,
      foregroundColor: c.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: c.text),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(c.primary),
        foregroundColor: WidgetStatePropertyAll(c.onPrimary),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(OkiRadii.md)),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStatePropertyAll(c.primary),
        side: WidgetStatePropertyAll(BorderSide(color: c.outline)),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(OkiRadii.md)),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStatePropertyAll(c.primary),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      hintStyle: textTheme.bodyMedium?.copyWith(color: c.muted),
      labelStyle: textTheme.bodyMedium?.copyWith(color: c.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(OkiRadii.md),
        borderSide: BorderSide(color: c.outline.withValues(alpha: 0.7)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(OkiRadii.md),
        borderSide: BorderSide(color: c.outline.withValues(alpha: 0.7)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(OkiRadii.md),
        borderSide: BorderSide(color: c.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(OkiRadii.md),
        borderSide: BorderSide(color: c.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(OkiRadii.md),
        borderSide: BorderSide(color: c.error, width: 1.6),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isLight ? const Color(0xFF1F2733) : c.surfaceHigh,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: isLight ? Colors.white : c.text,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(OkiRadii.md)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(OkiRadii.xl)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(OkiRadii.lg)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
    dividerTheme: DividerThemeData(
      color: c.outline.withValues(alpha: 0.45),
      thickness: 1,
      space: 1,
    ),
  );
}
