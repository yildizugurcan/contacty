import 'package:contacty/core/theme/font_enum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get heading1 => TextStyle(
    fontFamily: FontFamily.mulish.family,
    fontSize: 34.sp,
    fontWeight: CustomFontWeight.bold.weight,
    color: Colors.black,
  );

  static TextStyle get heading2 => TextStyle(
    fontFamily: FontFamily.mulish.family,
    fontSize: 24.sp,
    fontWeight: CustomFontWeight.extraBold.weight,
    color: Colors.black,
  );

  static TextStyle get heading3 => TextStyle(
    fontFamily: FontFamily.mulish.family,
    fontSize: 20.sp,
    fontWeight: CustomFontWeight.semiBold.weight,
    color: Colors.black,
  );

  static TextStyle get bodyLarge => TextStyle(
    fontFamily: FontFamily.mulish.family,
    fontSize: 16.sp,
    fontWeight: CustomFontWeight.medium.weight,
    color: Colors.black,
  );

  static TextStyle get bodyMedium => TextStyle(
    fontFamily: FontFamily.mulish.family,
    fontSize: 14.sp,
    fontWeight: CustomFontWeight.semiBold.weight,
    color: Colors.black,
  );

  static TextStyle get bodySmall => TextStyle(
    fontFamily: FontFamily.mulish.family,
    fontSize: 13.sp,
    fontWeight: CustomFontWeight.regular.weight,
    color: Colors.black,
  );

  static TextStyle get button => TextStyle(
    fontFamily: FontFamily.mulish.family,
    fontSize: 17.sp,
    fontWeight: CustomFontWeight.semiBold.weight,
    color: Colors.white,
  );

  static TextStyle get caption => TextStyle(
    fontFamily: FontFamily.mulish.family,
    fontSize: 12.sp,
    fontWeight: CustomFontWeight.regular.weight,
    color: Colors.grey,
  );
}
