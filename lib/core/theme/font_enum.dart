import 'package:flutter/material.dart';

enum FontFamily {
  mulish("Mulish");

  const FontFamily(this.family);

  final String family;
}

enum CustomFontWeight {
  light(FontWeight.w300),
  regular(FontWeight.w400),
  medium(FontWeight.w500),
  semiBold(FontWeight.w600),
  bold(FontWeight.w700),
  extraBold(FontWeight.w800);

  const CustomFontWeight(this.weight);

  final FontWeight weight;
}
