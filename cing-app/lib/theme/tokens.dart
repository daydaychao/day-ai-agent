import 'package:material_ui/material_ui.dart';

/// Design tokens — 來自 design_handoff_cing_app/README.md
class C {
  static const ink = Color(0xFF2A2A28);
  static const text = Color(0xFF3A3A3A);
  static const sub = Color(0xFF6E6A62);
  static const muted = Color(0xFFA8A29A);
  static const border = Color(0xFFE7E1D6);
  static const line = Color(0xFFF0EBE1);
  static const cream = Color(0xFFF5F1EA);
  static const paper = Color(0xFFFBF9F4);
  static const white = Color(0xFFFFFFFF);
  static const sage = Color(0xFFA8B8A0);
  static const sageDeep = Color(0xFF7C8F73);
  static const sageInk = Color(0xFF3F4A39);
  static const tint = Color(0xFFECEFE7);
  static const tintSoft = Color(0xFFF3F5EF);
  static const danger = Color(0xFFC2796B);

  // 輔助色
  static const amberBg = Color(0xFFF7F2E7);
  static const amberPill = Color(0xFFF3EEE3);
  static const amber = Color(0xFF9A7B43);
  static const amberDot = Color(0xFFC2A35A);
  static const liveBg = Color(0xFFEAF1E6);
  static const liveDot = Color(0xFF5E9F6E);
  static const dangerBg = Color(0xFFF6E9E6);
  static const dangerInk = Color(0xFFA85543);
  static const dangerCard = Color(0xFFFCF6F4);
  static const dangerBorder = Color(0xFFE7C9C0);
  static const rejectCard = Color(0xFFFAEEEA);
  static const rejectBorder = Color(0xFFE6C7BD);
  static const passBorder = Color(0xFFCFDBC6);
  static const grayPill = Color(0xFFEFECE6);
  static const cleanerAv = Color(0xFFEFE7D7);
  static const gradA = Color(0xFFEFF3EC);
  static const gradB = Color(0xFFE6EDE1);
  static const gradBorder = Color(0xFFD6E0CC);
  static const scrim = Color(0x572A2A28);
}

class R {
  static const card = 22.0;
  static const input = 14.0;
  static const pill = 999.0;
  static const sheet = 26.0;
}

class Sh {
  static const seg = [
    BoxShadow(color: Color(0x403C4637), blurRadius: 8, offset: Offset(0, 3), spreadRadius: -3)
  ];
  static const sageBtn = [
    BoxShadow(color: Color(0xB37C8F73), blurRadius: 22, offset: Offset(0, 10), spreadRadius: -10)
  ];
  static const toast = [
    BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 12), spreadRadius: -8)
  ];
}

const _fallback = [
  'Noto Sans TC',
  'PingFang TC',
  'Microsoft JhengHei',
  'Noto Sans CJK TC',
  'sans-serif',
];

class T {
  static TextStyle s(double size,
          {FontWeight w = FontWeight.w400,
          Color c = C.text,
          double? ls,
          double? h,
          bool tab = false}) =>
      TextStyle(
        fontSize: size,
        fontWeight: w,
        color: c,
        letterSpacing: ls,
        height: h,
        fontFamilyFallback: _fallback,
        fontFeatures: tab ? const [FontFeature.tabularFigures()] : null,
      );

  static final title = s(26, w: FontWeight.w700, c: C.ink, ls: -0.52);
  static final cardTitle = s(16.5, w: FontWeight.w700, c: C.ink);
  static final sub = s(13.5, c: C.sub);
  static final body = s(14.5, c: C.text);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: C.paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: C.sageDeep,
        surface: C.paper,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: Typography.blackMountainView.apply(
        fontFamilyFallback: _fallback,
        bodyColor: C.text,
        displayColor: C.ink,
      ),
    );
