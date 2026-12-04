import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF2563EB); // Xanh dương chủ đạo
  static const Color primaryLight = Color(0xFFDBEAFE);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color secondary = Color(0xFFF97316); // Cam, dùng cho giá và CTA
  static const Color secondarySoft = Color(0xFFFFF7ED);
  static const Color success = Color(0xFF16A34A); // Còn hàng
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color error = Color(0xFFDC2626); // Hết hàng, lỗi
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFF59E0B);
  static const Color background = Color(0xFFF8FAFC); // Nền tổng thể
  static const Color surface = Color(0xFFFFFFFF); // Nền card, dialog
  static const Color surfaceAlt = Color(0xFFF1F5F9);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color muted = Color(0xFF94A3B8);
  static const Color accent = Color(0xFF10B981);
  static const Color accentSoft = Color(0xFFD1FAE5);
  AppColors._(); // Constructor private, ngăn tạo instance
}

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.imageFrame,
    required this.productPlaceholder,
    required this.controlSurface,
    required this.controlBorder,
  });

  final Color imageFrame;
  final Color productPlaceholder;
  final Color controlSurface;
  final Color controlBorder;

  const AppSemanticColors.light()
      : imageFrame = const Color(0xFFF1F5F9),
        productPlaceholder = const Color(0xFFE8EDF4),
        controlSurface = const Color(0xFFF1F5F9),
        controlBorder = const Color(0xFFE2E8F0);

  const AppSemanticColors.dark()
      : imageFrame = const Color(0xFF252932),
        productPlaceholder = const Color(0xFF303540),
        controlSurface = const Color(0xFF242832),
        controlBorder = const Color(0xFF454B57);

  @override
  AppSemanticColors copyWith({
    Color? imageFrame,
    Color? productPlaceholder,
    Color? controlSurface,
    Color? controlBorder,
  }) {
    return AppSemanticColors(
      imageFrame: imageFrame ?? this.imageFrame,
      productPlaceholder: productPlaceholder ?? this.productPlaceholder,
      controlSurface: controlSurface ?? this.controlSurface,
      controlBorder: controlBorder ?? this.controlBorder,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      imageFrame: Color.lerp(imageFrame, other.imageFrame, t)!,
      productPlaceholder:
          Color.lerp(productPlaceholder, other.productPlaceholder, t)!,
      controlSurface: Color.lerp(controlSurface, other.controlSurface, t)!,
      controlBorder: Color.lerp(controlBorder, other.controlBorder, t)!,
    );
  }
}
