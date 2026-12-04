import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/common/app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  //main heading
  static TextStyle heading({
    double fontSize = 24,
    Color color = AppColors.primary,
  }){
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      color: color,
       );
  }

  //subheading
  static TextStyle subheading({
    double fontSize = 18,
    Color color = AppColors.text,
  }){
    return GoogleFonts.poppins(fontSize: fontSize,
    fontWeight: FontWeight.w600,
    color:color,
    );
  }

  //Normal body text
  static TextStyle body({
    double fontSize = 14,
    Color color = AppColors.text,
  }){
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: FontWeight.normal,
      color: color,
    );
  }

  //Button text
  static TextStyle button ({
    double fontSize = 15,
    Color color = Colors.white,
  }){
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }
  //small text
  static TextStyle small({
    double fontSize = 12,
    Color color = AppColors.text,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: FontWeight.normal,
      color: color,
    );
  }
}