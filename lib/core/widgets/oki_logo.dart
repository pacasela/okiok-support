import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// OkiOk wordmark with the "Support" product tag.
class OkiLogo extends StatelessWidget {
  const OkiLogo({super.key, this.fontSize = 30, this.showSupport = true, this.dark});

  final double fontSize;
  final bool showSupport;

  /// Optional override for dark surfaces (e.g. splash on brand blue).
  final bool? dark;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final darkSurface = dark ?? c.isDark;
    final primary = darkSurface ? Colors.white : c.primary;
    final rest = darkSurface ? Colors.white : c.text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Oki',
                style: TextStyle(
                  color: primary,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.2,
                ),
              ),
              TextSpan(
                text: 'Ok',
                style: TextStyle(
                  color: rest,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.2,
                ),
              ),
            ],
          ),
        ),
        if (showSupport) ...[
          const SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: fontSize * 0.22, vertical: fontSize * 0.08),
            decoration: BoxDecoration(
              color: darkSurface ? Colors.white.withValues(alpha: 0.16) : c.primaryContainer,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'SUPPORT',
              style: TextStyle(
                color: darkSurface ? Colors.white : c.onPrimaryContainer,
                fontSize: fontSize * 0.3,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                height: 1.2,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
