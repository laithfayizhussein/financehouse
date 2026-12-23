import 'package:flutter/material.dart';

/// Finance House palette (logo + website), as a theme extension.
class AppTheme extends ThemeExtension<AppTheme> {
  final Color primary;
  final Color sky;
  final Color navy;
  final Color navy2;
  final Color deep;
  final Color ink;
  final Color muted;
  final Color placeholder;
  final Color line;
  final Color background;
  final Color card;
  final Color track;
  final Color disabled;
  final Color offChip;
  final Color offChipText;
  final Color error;
  final Color errorBackground;
  final Color errorText;
  final Color success;
  final Color successBackground;
  final Color warning;
  final Color warningBackground;
  final Color warningText;
  final Color info;
  final Color infoBackground;
  final Color infoText;
  final Color offlineBar;
  final List<Color> avatarColors;

  const AppTheme({
    required this.primary,
    required this.sky,
    required this.navy,
    required this.navy2,
    required this.deep,
    required this.ink,
    required this.muted,
    required this.placeholder,
    required this.line,
    required this.background,
    required this.card,
    required this.track,
    required this.disabled,
    required this.offChip,
    required this.offChipText,
    required this.error,
    required this.errorBackground,
    required this.errorText,
    required this.success,
    required this.successBackground,
    required this.warning,
    required this.warningBackground,
    required this.warningText,
    required this.info,
    required this.infoBackground,
    required this.infoText,
    required this.offlineBar,
    required this.avatarColors,
  });

  /// Header, primary button and selected chip: `#034B70 → #1A93CC → #179BD7`.
  static const LinearGradient gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF034B70), Color(0xFF1A93CC), Color(0xFF179BD7)],
    stops: [0, 0.7, 1],
  );

  static const AppTheme light = AppTheme(
    primary: Color(0xFF1A93CC),
    sky: Color(0xFF009BDA),
    navy: Color(0xFF00426A),
    navy2: Color(0xFF16547D),
    deep: Color(0xFF034B70),
    ink: Color(0xFF1A191D),
    muted: Color(0xFF7D7D7D),
    placeholder: Color(0xFFA3AFB8),
    line: Color(0xFFE6EAEE),
    background: Color(0xFFF5F5F5),
    card: Color(0xFFFFFFFF),
    track: Color(0xFFEAF1F5),
    disabled: Color(0xFFC9D6DE),
    offChip: Color(0xFFF0F3F5),
    offChipText: Color(0xFFB9C4CB),
    error: Color(0xFFC52D2F),
    errorBackground: Color(0xFFFCE8E8),
    errorText: Color(0xFF9B1F21),
    success: Color(0xFF1E9E6A),
    successBackground: Color(0xFFE3F6EE),
    warning: Color(0xFFE59A1A),
    warningBackground: Color(0xFFFFF4E0),
    warningText: Color(0xFF8A5800),
    info: Color(0xFF1A93CC),
    infoBackground: Color(0xFFE4F3FB),
    infoText: Color(0xFF0E5F86),
    offlineBar: Color(0xFF1A191D),
    avatarColors: [Color(0xFF1A93CC), Color(0xFF00426A), Color(0xFF16547D), Color(0xFF4BB3E3), Color(0xFF5C7C93)],
  );

  @override
  AppTheme copyWith() => this;

  @override
  AppTheme lerp(covariant ThemeExtension<AppTheme>? other, double t) => this;
}

extension AppThemeExtension on BuildContext {
  AppTheme get colors => Theme.of(this).extension<AppTheme>() ?? AppTheme.light;
}
