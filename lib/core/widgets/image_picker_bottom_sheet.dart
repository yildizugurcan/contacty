import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_text_styles.dart';
import '../theme/font_enum.dart';
import '../utils/image_helper.dart';

class ImagePickerBottomSheet extends StatelessWidget {
  final bool hasExistingPhoto;
  final Function(String?) onImageSelected;

  const ImagePickerBottomSheet({super.key, required this.hasExistingPhoto, required this.onImageSelected});

  static Future<void> show({
    required BuildContext context,
    required bool hasExistingPhoto,
    required Function(String?) onImageSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          ImagePickerBottomSheet(hasExistingPhoto: hasExistingPhoto, onImageSelected: onImageSelected),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20.r), topRight: Radius.circular(20.r)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 20.h),
            _buildOptionButton(
              context: context,
              icon: 'camera',
              label: 'Camera',
              onTap: () async {
                Navigator.pop(context);
                final path = await ImageHelper.pickImage(ImageSource.camera);
                onImageSelected(path);
              },
            ),
            SizedBox(height: 16.h),
            _buildOptionButton(
              context: context,
              icon: 'gallery',
              label: 'Gallery',
              onTap: () async {
                Navigator.pop(context);
                final path = await ImageHelper.pickImage(ImageSource.gallery);
                onImageSelected(path);
              },
            ),
            if (hasExistingPhoto) ...[
              SizedBox(height: 16.h),
              _buildOptionButton(
                context: context,
                icon: 'delete',
                label: 'Remove Photo',
                onTap: () {
                  Navigator.pop(context);
                  onImageSelected(null);
                },
                isDestructive: true,
              ),
            ],
            SizedBox(height: 20.h),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: AppTextStyles.bodyLarge.copyWith(
                  color: const Color(0xFF0075FF),
                  fontWeight: CustomFontWeight.bold.weight,
                ),
              ),
            ),
            SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton({
    required BuildContext context,
    required String icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? Colors.red : Colors.black;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.5.w),
          borderRadius: BorderRadius.circular(50.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icon/$icon.svg',
              width: 20.w,
              height: 20.h,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            SizedBox(width: 12.w),
            Text(
              label,
              style: AppTextStyles.bodyLarge.copyWith(fontWeight: CustomFontWeight.semiBold.weight, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
