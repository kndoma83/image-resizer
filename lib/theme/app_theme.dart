import 'package:flutter/material.dart';

class GalpiColors {
  // 종이 배경
  static const paper = Color(0xFFF8F5EE);       // 크림 오프화이트
  static const paperDark = Color(0xFFEFEBE1);   // 살짝 어두운 종이색
  // 텍스트
  static const ink = Color(0xFF2D2D35);          // 차콜
  static const inkLight = Color(0xFF6B6B78);     // 연한 차콜 (힌트/보조)
  // 포인트 — 테라코타
  static const accent = Color(0xFFB85C4A);
  static const accentSoft = Color(0xFFF2E8E5);
  // 그리드 선
  static const gridLine = Color(0xFFE2DCCF);
}

class GalpiTextStyles {
  static const _baseFamily = 'serif'; // 추후 폰트 임베드 시 교체

  static const pageDate = TextStyle(
    fontFamily: _baseFamily,
    fontSize: 11,
    letterSpacing: 1.5,
    color: GalpiColors.inkLight,
    fontWeight: FontWeight.w400,
  );

  static const pageNumber = TextStyle(
    fontFamily: _baseFamily,
    fontSize: 10,
    letterSpacing: 1.0,
    color: GalpiColors.inkLight,
  );

  static const body = TextStyle(
    fontFamily: _baseFamily,
    fontSize: 15,
    height: 1.85,
    color: GalpiColors.ink,
    fontWeight: FontWeight.w400,
  );

  static const tocEntry = TextStyle(
    fontFamily: _baseFamily,
    fontSize: 13,
    height: 1.7,
    color: GalpiColors.ink,
  );
}

ThemeData galpiTheme() {
  return ThemeData(
    scaffoldBackgroundColor: GalpiColors.paper,
    colorScheme: const ColorScheme.light(
      primary: GalpiColors.accent,
      surface: GalpiColors.paper,
      onSurface: GalpiColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: GalpiColors.paper,
      elevation: 0,
      iconTheme: IconThemeData(color: GalpiColors.ink),
      titleTextStyle: TextStyle(
        color: GalpiColors.ink,
        fontSize: 14,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w500,
      ),
    ),
    textTheme: const TextTheme(
      bodyMedium: GalpiTextStyles.body,
    ),
  );
}
