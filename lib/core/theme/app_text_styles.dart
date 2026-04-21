import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle cinzelBold({
    double fontSize = 22,
    Color color = AppColors.textPrimary,
    double letterSpacing = 0.5,
  }) =>
      GoogleFonts.cinzel(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: letterSpacing,
      );

  static TextStyle cinzelRegular({
    double fontSize = 18,
    Color color = AppColors.textPrimary,
    double letterSpacing = 0.5,
  }) =>
      GoogleFonts.cinzel(
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        color: color,
        letterSpacing: letterSpacing,
      );
}
