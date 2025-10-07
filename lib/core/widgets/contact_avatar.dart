import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_text_styles.dart';
import '../theme/font_enum.dart';
import '../utils/image_helper.dart';

class ContactAvatar extends StatelessWidget {
  final String? photoPath;
  final String initials;
  final double radius;
  final Color backgroundColor;
  final Color textColor;
  final Widget? badge;

  const ContactAvatar({
    super.key,
    this.photoPath,
    required this.initials,
    this.radius = 28,
    this.backgroundColor = const Color(0xFFEDFAFF),
    this.textColor = const Color(0xFF0075FF),
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: radius.r,
          backgroundColor: _hasPhoto ? Colors.transparent : backgroundColor,
          backgroundImage: _hasPhoto ? _getImageProvider() : null,
          child: !_hasPhoto
              ? Text(
                  initials,
                  style: AppTextStyles.heading3.copyWith(
                    color: textColor,
                    fontWeight: CustomFontWeight.semiBold.weight,
                    fontSize: radius * 0.5,
                  ),
                )
              : null,
        ),
        if (badge != null) Positioned(right: 0, bottom: 0, child: badge!),
      ],
    );
  }

  bool get _hasPhoto => photoPath != null && photoPath!.isNotEmpty;

  ImageProvider? _getImageProvider() {
    if (!_hasPhoto) return null;

    if (ImageHelper.isNetworkPath(photoPath)) {
      return NetworkImage(photoPath!);
    } else {
      return FileImage(File(photoPath!));
    }
  }
}
