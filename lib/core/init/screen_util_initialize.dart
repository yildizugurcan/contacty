import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ScreenUtilInitialize {
  final double designSizeWidth = 390;
  final double designSizeHeight = 844;

  Widget init({required Widget Function(BuildContext, Widget?)? builder}) {
    return ScreenUtilInit(
      designSize: Size(designSizeWidth, designSizeHeight),
      minTextAdapt: true,
      useInheritedMediaQuery: true,
      splitScreenMode: true,
      builder: builder,
    );
  }
}
