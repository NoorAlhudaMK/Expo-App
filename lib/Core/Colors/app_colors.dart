import 'package:flutter/material.dart';

class AppColors {
  static bool isDark = false;

  Color get scaffoldBackground =>
      isDark
          ? const Color(0xFFF4F4F4)
          : const Color(0xFFFAFAFA);

  Color get primary => const Color(0xFFF5B726);

  Color get mintAccent => const Color(0xFFF5B726);

  Color get goldAccent => const Color(0xFFF5B726);

  Color get textMain =>
      isDark
          ? Colors.white
          : const Color(0xFF22172b);

  Color get textSecondary => const Color(0xFF7E7A8A);

  Color get inputFill => const Color(0xFFF8FAFC);

  Color get inputBorder => const Color(0xFFE2E2E2);

  Color get secondaryBtnBg => const Color(0xFFF8FAFC);

  Color get deleteBtnBg => const Color(0xFFF89696);

  Color get inActiveCategoryBg => const Color(0xFFF1F1F1);
}