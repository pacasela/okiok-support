import 'package:material_ui/material_ui.dart';

/// OkiOk brand design tokens.
///
/// Mirrors the palette used by the OkiOk web platform and the OkiOk mobile
/// client: the brand is blue (#415F91) with light-blue accents on light
/// neutral surfaces, and light-blue-on-graphite in the dark theme.
@immutable
class OkiColors extends ThemeExtension<OkiColors> {
  const OkiColors({
    required this.brightness,
    required this.surface,
    required this.surfaceLow,
    required this.surfaceContainer,
    required this.surfaceHigh,
    required this.card,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.accent,
    required this.text,
    required this.muted,
    required this.outline,
    required this.circle,
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.error,
    required this.errorBg,
    required this.info,
    required this.infoBg,
    required this.scrim,
  });

  final Brightness brightness;
  final Color surface;
  final Color surfaceLow;
  final Color surfaceContainer;
  final Color surfaceHigh;
  final Color card;

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color accent;

  final Color text;
  final Color muted;
  final Color outline;
  final Color circle;
  final Color scrim;

  final Color success;
  final Color successBg;
  final Color warning;
  final Color warningBg;
  final Color error;
  final Color errorBg;
  final Color info;
  final Color infoBg;

  bool get isDark => brightness == Brightness.dark;

  static const light = OkiColors(
    brightness: Brightness.light,
    surface: Color(0xFFF9F9FF),
    surfaceLow: Color(0xFFF3F4FA),
    surfaceContainer: Color(0xFFECEDF4),
    surfaceHigh: Color(0xFFE6E8F0),
    card: Color(0xFFFDFCFF),
    primary: Color(0xFF415F91),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD6E3FF),
    onPrimaryContainer: Color(0xFF102E55),
    accent: Color(0xFF6E96C8),
    text: Color(0xFF191C20),
    muted: Color(0xFF535B6A),
    outline: Color(0xFFC4C8D3),
    circle: Color(0xFFDCE6FF),
    success: Color(0xFF2E7D5B),
    successBg: Color(0xFFEAF7F1),
    warning: Color(0xFF8A5A12),
    warningBg: Color(0xFFFFF6E6),
    error: Color(0xFFB3261E),
    errorBg: Color(0xFFFDECEA),
    info: Color(0xFF3A5F8F),
    infoBg: Color(0xFFE9F0FB),
    scrim: Color(0x80111B37),
  );

  static const dark = OkiColors(
    brightness: Brightness.dark,
    surface: Color(0xFF14161A),
    surfaceLow: Color(0xFF1C1E23),
    surfaceContainer: Color(0xFF23262C),
    surfaceHigh: Color(0xFF2D3139),
    card: Color(0xFF24272D),
    primary: Color(0xFFB3CCF5),
    onPrimary: Color(0xFF112C50),
    primaryContainer: Color(0xFF2C3D56),
    onPrimaryContainer: Color(0xFFD8E6FF),
    accent: Color(0xFF7FA7D9),
    text: Color(0xFFECEEF4),
    muted: Color(0xFFBBC1CC),
    outline: Color(0xFF454A55),
    circle: Color(0xFF2C333F),
    success: Color(0xFF4CC38A),
    successBg: Color(0xFF1B3328),
    warning: Color(0xFFE0B15A),
    warningBg: Color(0xFF3A2F1B),
    error: Color(0xFFE26A73),
    errorBg: Color(0xFF3A2024),
    info: Color(0xFF9FC1EE),
    infoBg: Color(0xFF22304A),
    scrim: Color(0x99000000),
  );

  @override
  OkiColors copyWith({
    Brightness? brightness,
    Color? surface,
    Color? surfaceLow,
    Color? surfaceContainer,
    Color? surfaceHigh,
    Color? card,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? accent,
    Color? text,
    Color? muted,
    Color? outline,
    Color? circle,
    Color? scrim,
    Color? success,
    Color? successBg,
    Color? warning,
    Color? warningBg,
    Color? error,
    Color? errorBg,
    Color? info,
    Color? infoBg,
  }) {
    return OkiColors(
      brightness: brightness ?? this.brightness,
      surface: surface ?? this.surface,
      surfaceLow: surfaceLow ?? this.surfaceLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      card: card ?? this.card,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      accent: accent ?? this.accent,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      outline: outline ?? this.outline,
      circle: circle ?? this.circle,
      scrim: scrim ?? this.scrim,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      error: error ?? this.error,
      errorBg: errorBg ?? this.errorBg,
      info: info ?? this.info,
      infoBg: infoBg ?? this.infoBg,
    );
  }

  @override
  OkiColors lerp(ThemeExtension<OkiColors>? other, double t) {
    if (other is! OkiColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return OkiColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      surface: c(surface, other.surface),
      surfaceLow: c(surfaceLow, other.surfaceLow),
      surfaceContainer: c(surfaceContainer, other.surfaceContainer),
      surfaceHigh: c(surfaceHigh, other.surfaceHigh),
      card: c(card, other.card),
      primary: c(primary, other.primary),
      onPrimary: c(onPrimary, other.onPrimary),
      primaryContainer: c(primaryContainer, other.primaryContainer),
      onPrimaryContainer: c(onPrimaryContainer, other.onPrimaryContainer),
      accent: c(accent, other.accent),
      text: c(text, other.text),
      muted: c(muted, other.muted),
      outline: c(outline, other.outline),
      circle: c(circle, other.circle),
      scrim: c(scrim, other.scrim),
      success: c(success, other.success),
      successBg: c(successBg, other.successBg),
      warning: c(warning, other.warning),
      warningBg: c(warningBg, other.warningBg),
      error: c(error, other.error),
      errorBg: c(errorBg, other.errorBg),
      info: c(info, other.info),
      infoBg: c(infoBg, other.infoBg),
    );
  }

  /// Convenience accessor: `context.oki`.
  static OkiColors of(BuildContext context) =>
      Theme.of(context).extension<OkiColors>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);
}

extension OkiColorsContext on BuildContext {
  OkiColors get oki => OkiColors.of(this);
  TextTheme get texts => Theme.of(this).textTheme;
}

/// Spacing scale (4-pt grid).
abstract final class OkiSpacing {
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
}

/// Corner radii: compact CRM cards, not pill-shaped everything.
abstract final class OkiRadii {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
}
